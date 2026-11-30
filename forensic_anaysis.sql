-- 2. SAMPLE DATA INSERTION
INSERT INTO users VALUES
(101, '2026-08-01', 'Hitech City',   'DEV_A1', 'Organic'),
(102, '2026-08-03', 'Hitech City',   'DEV_B2', 'Paid_Ads'),
(103, '2026-08-05', 'Gachibowli',    'DEV_C3', 'Referral'),
(104, '2026-08-10', 'Gachibowli',    'DEV_C3', 'Referral'),
(105, '2026-08-12', 'Gachibowli',    'DEV_C3', 'Referral'),
(106, '2026-08-15', 'Banjara Hills', 'DEV_D4', 'Organic'),
(107, '2026-08-18', 'Banjara Hills', 'DEV_E5', 'Paid_Ads'),
(108, '2026-08-20', 'Madhapur',      'DEV_F6', 'Referral'),
(109, '2026-08-22', 'Madhapur',      'DEV_G7', 'Organic'),
(110, '2026-08-25', 'Hitech City',   'DEV_H8', 'Paid_Ads');

INSERT INTO merchants VALUES
(201, 'Biryani Express Hub',   'Hitech City',   'Restaurant',   0.22),
(202, 'QuickMart Dark Store',  'Hitech City',   'Grocery',      0.18),
(203, 'Spice Route Kitchen',   'Gachibowli',    'Restaurant',   0.25),
(204, 'Urban Bowl Co.',        'Banjara Hills', 'Healthy',      0.20),
(205, 'Midnight Cravings Lab', 'Madhapur',      'CloudKitchen', 0.24);

INSERT INTO promos VALUES
('WELCOME150', 'NEW_USER',     150.00, 299.00),
('SAVE80',     'WINBACK',       80.00, 350.00),
('SORRY100',   'LATE_APOLOGY', 100.00, 200.00);

INSERT INTO orders VALUES
(1001, 101, 201, 'WELCOME150', 'DELIVERED',       '2026-08-01 13:10:00', '2026-08-01 13:38:00', 35, 420.00, 30.00, 45.00),
(1002, 101, 204, NULL,         'DELIVERED',       '2026-08-09 20:05:00', '2026-08-09 20:33:00', 35, 550.00, 40.00, 50.00),
(1003, 101, 202, NULL,         'DELIVERED',       '2026-08-19 19:15:00', '2026-08-19 19:40:00', 30, 680.00, 25.00, 40.00),
(1004, 103, 203, 'WELCOME150', 'DELIVERED',       '2026-08-05 14:00:00', '2026-08-05 14:25:00', 35, 305.00, 20.00, 45.00),
(1005, 104, 203, 'WELCOME150', 'DELIVERED',       '2026-08-10 14:15:00', '2026-08-10 14:42:00', 35, 310.00, 20.00, 45.00),
(1006, 105, 203, 'WELCOME150', 'DELIVERED',       '2026-08-12 14:30:00', '2026-08-12 14:58:00', 35, 300.00, 20.00, 45.00),
(1007, 102, 201, NULL,         'DUPLICATE_RETRY', '2026-08-04 20:10:00', NULL,                  35, 480.00, 30.00, 0.00),
(1008, 102, 201, NULL,         'DELIVERED',       '2026-08-04 20:10:45', '2026-08-04 20:58:00', 35, 480.00, 30.00, 55.00),
(1009, 106, 201, NULL,         'DELIVERED',       '2026-08-16 20:20:00', '2026-08-16 21:14:00', 35, 620.00, 40.00, 60.00),
(1010, 107, 201, 'SAVE80',     'DELIVERED',       '2026-08-18 20:45:00', '2026-08-18 21:42:00', 35, 510.00, 35.00, 60.00),
(1011, 108, 205, 'WELCOME150', 'DELIVERED',       '2026-08-20 21:10:00', '2026-08-20 22:08:00', 40, 450.00, 30.00, 65.00),
(1012, 109, 205, NULL,         'DELIVERED',       '2026-08-22 21:30:00', '2026-08-22 22:25:00', 40, 590.00, 35.00, 65.00),
(1013, 110, 205, 'SORRY100',   'DELIVERED',       '2026-08-26 20:50:00', '2026-08-26 21:49:00', 40, 390.00, 30.00, 65.00),
(1014, 106, 204, NULL,         'DELIVERED',       '2026-08-21 12:40:00', '2026-08-21 13:05:00', 35, 720.00, 40.00, 45.00),
(1015, 102, 202, NULL,         'DELIVERED',       '2026-08-24 11:15:00', '2026-08-24 11:37:00', 30, 840.00, 25.00, 40.00),
(1016, 109, 204, NULL,         'CANCELLED',       '2026-08-27 19:40:00', NULL,                  35, 410.00, 0.00,  20.00);

INSERT INTO order_refunds VALUES
(501, 1008, 'LATE_DELIVERY',  120.00),
(502, 1009, 'LATE_DELIVERY',  150.00),
(503, 1010, 'LATE_DELIVERY',  130.00),
(504, 1011, 'LATE_DELIVERY',  150.00),
(505, 1012, 'MISSING_ITEM',   180.00),
(506, 1013, 'LATE_DELIVERY',  140.00),
(507, 1016, 'COURIER_CANCEL', 410.00);

-- ============================================================
-- QUERY 1: CLEAN ORDER ECONOMICS (PROFIT / LOSS PER ORDER)
-- ============================================================
WITH refund_agg AS (
    SELECT order_id, SUM(refund_amount) AS total_refund
    FROM order_refunds
    GROUP BY order_id
),
order_econ AS (
    SELECT
        o.order_id,
        o.user_id,
        u.device_fingerprint,
        m.merchant_name,
        o.order_status,
        o.promo_code,
        o.promised_mins,
        ROUND(EXTRACT(EPOCH FROM (o.delivered_at - o.order_created_at)) / 60.0, 1) AS actual_mins,
        CASE
            WHEN o.order_status = 'DELIVERED'
                 AND EXTRACT(EPOCH FROM (o.delivered_at - o.order_created_at)) / 60.0 > o.promised_mins
            THEN 'LATE'
            WHEN o.order_status = 'DELIVERED' THEN 'ON_TIME'
            ELSE o.order_status
        END AS sla_status,
        CASE
            WHEN o.order_status = 'DELIVERED' THEN o.item_subtotal * m.commission_rate
            ELSE 0.00
        END AS commission_earned,
        o.delivery_fee_collected,
        o.courier_payout,
        COALESCE(p.discount_amount, 0.00) AS promo_cost,
        COALESCE(r.total_refund, 0.00) AS refund_cost
    FROM orders o
    JOIN users u ON o.user_id = u.user_id
    JOIN merchants m ON o.merchant_id = m.merchant_id
    LEFT JOIN promos p ON o.promo_code = p.promo_code
    LEFT JOIN refund_agg r ON o.order_id = r.order_id
    WHERE o.order_status <> 'DUPLICATE_RETRY'
)
SELECT
    order_id,
    merchant_name,
    order_status,
    sla_status,
    actual_mins,
    promised_mins,
    ROUND(commission_earned + delivery_fee_collected - courier_payout - promo_cost - refund_cost, 2) AS net_contribution_margin
FROM order_econ
ORDER BY order_id;

-- ============================================================
-- QUERY 2: DEVICE PROMO ABUSE CHECK (SAME DEVICE, MULTIPLE USERS)
-- ============================================================
SELECT
    u.device_fingerprint,
    u.city_zone,
    COUNT(DISTINCT u.user_id) AS distinct_users_on_device,
    COUNT(o.order_id) AS promo_orders_count,
    COALESCE(SUM(p.discount_amount), 0.00) AS total_promo_leakage
FROM users u
JOIN orders o ON u.user_id = o.user_id
JOIN promos p ON o.promo_code = p.promo_code
WHERE o.order_status <> 'DUPLICATE_RETRY'
GROUP BY u.device_fingerprint, u.city_zone
HAVING COUNT(DISTINCT u.user_id) > 1
ORDER BY total_promo_leakage DESC;

-- ============================================================
-- QUERY 3: MERCHANT SLA BREACH & REFUND LEAKAGE SUMMARY
-- ============================================================
SELECT
    m.merchant_name,
    m.city_zone,
    COUNT(*) FILTER (WHERE o.order_status = 'DELIVERED') AS delivered_orders,
    COUNT(*) FILTER (
        WHERE o.order_status = 'DELIVERED'
          AND EXTRACT(EPOCH FROM (o.delivered_at - o.order_created_at)) / 60.0 > o.promised_mins
    ) AS late_orders,
    COALESCE(SUM(r.refund_amount), 0.00) AS total_refund_loss
FROM merchants m
LEFT JOIN orders o
    ON m.merchant_id = o.merchant_id
   AND o.order_status <> 'DUPLICATE_RETRY'
LEFT JOIN order_refunds r
    ON o.order_id = r.order_id
GROUP BY m.merchant_id, m.merchant_name, m.city_zone
ORDER BY total_refund_loss DESC;
