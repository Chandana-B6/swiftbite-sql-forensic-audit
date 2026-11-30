-- ============================================================
-- SWIFTBITE FORENSIC AUDIT: FULL SQL SCRIPT (POSTGRESQL)
-- ============================================================

DROP TABLE IF EXISTS order_refunds;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS promos;
DROP TABLE IF EXISTS merchants;
DROP TABLE IF EXISTS users;

-- 1. TABLES CREATE CHEYADAM
CREATE TABLE users (
    user_id INT PRIMARY KEY,
    signup_date DATE NOT NULL,
    city_zone VARCHAR(30) NOT NULL,
    device_fingerprint VARCHAR(50) NOT NULL,
    acquisition_channel VARCHAR(30) NOT NULL
);

CREATE TABLE merchants (
    merchant_id INT PRIMARY KEY,
    merchant_name VARCHAR(60) NOT NULL,
    city_zone VARCHAR(30) NOT NULL,
    category VARCHAR(30) NOT NULL,
    commission_rate NUMERIC(4,2) NOT NULL
);

CREATE TABLE promos (
    promo_code VARCHAR(20) PRIMARY KEY,
    promo_type VARCHAR(20) NOT NULL,
    discount_amount NUMERIC(8,2) NOT NULL,
    min_order_value NUMERIC(8,2) NOT NULL
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    user_id INT REFERENCES users(user_id),
    merchant_id INT REFERENCES merchants(merchant_id),
    promo_code VARCHAR(20) REFERENCES promos(promo_code),
    order_status VARCHAR(20) NOT NULL,
    order_created_at TIMESTAMP NOT NULL,
    delivered_at TIMESTAMP,
    promised_mins INT NOT NULL,
    item_subtotal NUMERIC(8,2) NOT NULL,
    delivery_fee_collected NUMERIC(8,2) NOT NULL,
    courier_payout NUMERIC(8,2) NOT NULL
);

CREATE TABLE order_refunds (
    refund_id INT PRIMARY KEY,
    order_id INT REFERENCES orders(order_id),
    refund_reason VARCHAR(40) NOT NULL,
    refund_amount NUMERIC(8,2) NOT NULL
);

