-- Level 5: menguji temuan Level 1-4 sebelum dijadikan rekomendasi.
-- "Pengiriman batal" = delivery_status 'Shipping canceled', yaitu seluruh
-- pesanan berstatus CANCELED dan SUSPECTED_FRAUD.

-- 10. KPI utama dengan dan tanpa pengiriman batal.
SELECT
    'Semua pesanan' AS scope,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit,
    ROUND(100.0 * SUM(order_profit_per_order) / SUM(sales), 2) AS profit_margin_percentage,
    ROUND(100.0 * AVG(late_delivery_risk), 2) AS late_delivery_percentage
FROM orders
UNION ALL
SELECT
    'Tanpa pengiriman batal',
    COUNT(DISTINCT order_id),
    ROUND(SUM(sales), 2),
    ROUND(SUM(order_profit_per_order), 2),
    ROUND(100.0 * SUM(order_profit_per_order) / SUM(sales), 2),
    ROUND(100.0 * AVG(late_delivery_risk), 2)
FROM orders
WHERE delivery_status <> 'Shipping canceled';

-- 11. Apakah penurunan akhir 2017 berasal dari jumlah pesanan atau isi pesanan?
SELECT
    strftime('%Y-%m', order_date) AS order_month,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT category_name) AS active_categories,
    ROUND(1.0 * COUNT(*) / COUNT(DISTINCT order_id), 2) AS items_per_order,
    ROUND(SUM(sales) / COUNT(DISTINCT order_id), 2) AS sales_per_order,
    ROUND(SUM(sales), 2) AS total_sales
FROM orders
WHERE order_date >= '2017-07-01'
GROUP BY order_month
ORDER BY order_month;

-- 12. Masa jual tiap kategori: kategori lama (kecuali Books) berhenti paling
-- lambat 2 Oktober 2017, kategori baru hanya terjual pada beberapa hari.
SELECT
    category_name,
    DATE(MIN(order_date)) AS first_sale,
    DATE(MAX(order_date)) AS last_sale,
    COUNT(DISTINCT DATE(order_date)) AS days_with_sales,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit,
    ROUND(100.0 * SUM(order_profit_per_order) / SUM(sales), 2) AS profit_margin_percentage
FROM orders
GROUP BY category_name
ORDER BY total_sales DESC;

-- 13. Pelanggan sebelum dan sesudah pergantian katalog.
WITH first_order AS (
    SELECT customer_id, MIN(order_date) AS first_order_date
    FROM orders
    GROUP BY customer_id
)
SELECT
    CASE WHEN o.order_date < '2017-10-03' THEN '1. Sampai 2 Okt 2017'
         ELSE '2. Mulai 3 Okt 2017' END AS period,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS total_customers,
    COUNT(DISTINCT CASE WHEN f.first_order_date < '2017-10-03'
                        THEN o.customer_id END) AS customers_from_first_period
FROM orders AS o
JOIN first_order AS f ON f.customer_id = o.customer_id
GROUP BY period
ORDER BY period;

-- 14. Janji vs realisasi hari pengiriman (tanpa pengiriman batal).
SELECT
    shipping_mode,
    COUNT(*) AS total_order_items,
    MIN(days_for_shipment_scheduled) AS promised_days,
    ROUND(AVG(days_for_shipping_real), 2) AS avg_actual_days,
    MIN(days_for_shipping_real) AS fastest_days,
    MAX(days_for_shipping_real) AS slowest_days,
    ROUND(100.0 * AVG(late_delivery_risk), 2) AS late_delivery_percentage
FROM orders
WHERE delivery_status <> 'Shipping canceled'
GROUP BY shipping_mode
ORDER BY late_delivery_percentage DESC;

-- 15. Simulasi: persentase terlambat bila janji pengiriman diubah.
WITH RECURSIVE promise(promised_days) AS (
    SELECT 1
    UNION ALL
    SELECT promised_days + 1 FROM promise WHERE promised_days < 6
)
SELECT
    o.shipping_mode,
    p.promised_days,
    ROUND(100.0 * AVG(o.days_for_shipping_real > p.promised_days), 2) AS late_delivery_percentage
FROM orders AS o
CROSS JOIN promise AS p
WHERE o.delivery_status <> 'Shipping canceled'
  AND o.shipping_mode IN ('First Class', 'Second Class', 'Standard Class')
GROUP BY o.shipping_mode, p.promised_days
ORDER BY o.shipping_mode, p.promised_days;

-- 15b. Skenario janji: total item terlambat bila janji First dan Second Class diubah.
WITH scenario(scenario_name, first_class_days, second_class_days) AS (
    VALUES ('1 Kini', 1, 2), ('2 Bertahap', 2, 2), ('3 Menengah', 2, 3), ('4 Penuh', 2, 4)
)
SELECT
    s.scenario_name,
    s.first_class_days,
    s.second_class_days,
    SUM(o.days_for_shipping_real > CASE o.shipping_mode
        WHEN 'First Class' THEN s.first_class_days
        WHEN 'Second Class' THEN s.second_class_days
        ELSE o.days_for_shipment_scheduled END) AS late_items,
    ROUND(100.0 * AVG(o.days_for_shipping_real > CASE o.shipping_mode
        WHEN 'First Class' THEN s.first_class_days
        WHEN 'Second Class' THEN s.second_class_days
        ELSE o.days_for_shipment_scheduled END), 2) AS late_delivery_percentage
FROM orders AS o
CROSS JOIN scenario AS s
WHERE o.delivery_status <> 'Shipping canceled'
GROUP BY s.scenario_name, s.first_class_days, s.second_class_days
ORDER BY s.scenario_name;

-- 15c. Porsi item, keterlambatan, dan profit tiap mode pengiriman.
SELECT
    shipping_mode,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS item_share_percentage,
    ROUND(100.0 * SUM(late_delivery_risk) / SUM(SUM(late_delivery_risk)) OVER (), 2) AS late_share_percentage,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit,
    ROUND(100.0 * SUM(order_profit_per_order) / SUM(SUM(order_profit_per_order)) OVER (), 2) AS profit_share_percentage
FROM orders
WHERE delivery_status <> 'Shipping canceled'
GROUP BY shipping_mode
ORDER BY late_share_percentage DESC;

-- 16. Apakah diskon besar membuat item lebih sering rugi?
SELECT
    order_item_discount_rate,
    COUNT(*) AS total_order_items,
    ROUND(100.0 * AVG(order_profit_per_order < 0), 2) AS loss_item_percentage,
    ROUND(100.0 * SUM(order_profit_per_order) / SUM(order_item_total), 2) AS net_margin_percentage,
    ROUND(AVG(order_item_quantity), 2) AS avg_quantity,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit
FROM orders
GROUP BY order_item_discount_rate
ORDER BY order_item_discount_rate;

-- 16b. Total kerugian dari item rugi dan total potongan diskon.
SELECT
    ROUND(100.0 * AVG(order_profit_per_order < 0), 2) AS loss_item_percentage,
    ROUND(SUM(MIN(order_profit_per_order, 0)), 2) AS total_loss,
    ROUND(SUM(order_item_discount), 2) AS total_discount
FROM orders;

-- 17. Apakah pesanan rugi lebih sering terlambat? Bandingkan jumlah aktual
-- dengan jumlah yang diharapkan bila keduanya tidak berhubungan.
WITH order_risk AS (
    SELECT
        order_id,
        SUM(order_profit_per_order) < 0 AS is_loss,
        MAX(late_delivery_risk) AS is_late
    FROM orders
    GROUP BY order_id
)
SELECT
    SUM(is_loss * is_late) AS actual_orders,
    ROUND(AVG(is_loss) * AVG(is_late) * COUNT(*), 0) AS expected_if_unrelated,
    ROUND(100.0 * SUM(is_loss * is_late) / SUM(is_loss), 2) AS late_percentage_loss_orders,
    ROUND(100.0 * SUM((1 - is_loss) * is_late) / SUM(1 - is_loss), 2) AS late_percentage_profit_orders
FROM order_risk;

-- 18a. Tingkat suspected fraud per pasar (bukan hanya jumlahnya).
SELECT
    market,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT CASE WHEN order_status = 'SUSPECTED_FRAUD' THEN order_id END) AS fraud_orders,
    ROUND(
        100.0 * COUNT(DISTINCT CASE WHEN order_status = 'SUSPECTED_FRAUD' THEN order_id END)
        / COUNT(DISTINCT order_id),
        2
    ) AS fraud_rate_percentage
FROM orders
GROUP BY market
ORDER BY fraud_rate_percentage DESC;

-- 18b. Tingkat suspected fraud per metode pembayaran, dan berapa yang tetap dikirim.
SELECT
    type AS payment_type,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT CASE WHEN order_status = 'SUSPECTED_FRAUD' THEN order_id END) AS fraud_orders,
    ROUND(
        100.0 * COUNT(DISTINCT CASE WHEN order_status = 'SUSPECTED_FRAUD' THEN order_id END)
        / COUNT(DISTINCT order_id),
        2
    ) AS fraud_rate_percentage,
    COUNT(DISTINCT CASE WHEN order_status = 'SUSPECTED_FRAUD'
                         AND delivery_status <> 'Shipping canceled'
                        THEN order_id END) AS fraud_orders_shipped
FROM orders
GROUP BY type
ORDER BY fraud_rate_percentage DESC;
