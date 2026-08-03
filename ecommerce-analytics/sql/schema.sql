-- ============================================================================
-- E-Ticaret Müşteri Analitiği — Şema
-- Kaynak veri seti: Olist Brazilian E-Commerce (Kaggle)
-- https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS raw;
SET search_path TO raw, public;

-- ── Müşteriler ──────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS customers (
  customer_id              VARCHAR(64) PRIMARY KEY,
  customer_unique_id       VARCHAR(64) NOT NULL,
  customer_zip_code_prefix VARCHAR(10),
  customer_city            VARCHAR(100),
  customer_state           VARCHAR(2)
);
CREATE INDEX IF NOT EXISTS idx_customers_unique_id ON customers(customer_unique_id);

-- ── Satıcılar ───────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS sellers (
  seller_id              VARCHAR(64) PRIMARY KEY,
  seller_zip_code_prefix VARCHAR(10),
  seller_city             VARCHAR(100),
  seller_state             VARCHAR(2)
);

-- ── Ürün kategori çevirisi (PT → EN) ───────────────────────────────────
CREATE TABLE IF NOT EXISTS product_category_translation (
  product_category_name          VARCHAR(100) PRIMARY KEY,
  product_category_name_english  VARCHAR(100)
);

-- ── Ürünler ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS products (
  product_id                 VARCHAR(64) PRIMARY KEY,
  product_category_name      VARCHAR(100) REFERENCES product_category_translation(product_category_name),
  product_name_length        INT,
  product_description_length INT,
  product_photos_qty         INT,
  product_weight_g           NUMERIC,
  product_length_cm          NUMERIC,
  product_height_cm          NUMERIC,
  product_width_cm           NUMERIC
);

-- ── Siparişler ──────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS orders (
  order_id                      VARCHAR(64) PRIMARY KEY,
  customer_id                   VARCHAR(64) NOT NULL REFERENCES customers(customer_id),
  order_status                  VARCHAR(20),
  order_purchase_timestamp      TIMESTAMP,
  order_approved_at             TIMESTAMP,
  order_delivered_carrier_date  TIMESTAMP,
  order_delivered_customer_date TIMESTAMP,
  order_estimated_delivery_date TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_purchase_ts ON orders(order_purchase_timestamp);
CREATE INDEX IF NOT EXISTS idx_orders_status      ON orders(order_status);

-- ── Sipariş kalemleri ───────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS order_items (
  order_id            VARCHAR(64) NOT NULL REFERENCES orders(order_id),
  order_item_id       INT NOT NULL,
  product_id          VARCHAR(64) REFERENCES products(product_id),
  seller_id           VARCHAR(64) REFERENCES sellers(seller_id),
  shipping_limit_date TIMESTAMP,
  price                NUMERIC(12,2),
  freight_value        NUMERIC(12,2),
  PRIMARY KEY (order_id, order_item_id)
);
CREATE INDEX IF NOT EXISTS idx_order_items_product_id ON order_items(product_id);
CREATE INDEX IF NOT EXISTS idx_order_items_seller_id  ON order_items(seller_id);

-- ── Ödemeler ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS order_payments (
  order_id             VARCHAR(64) NOT NULL REFERENCES orders(order_id),
  payment_sequential   INT NOT NULL,
  payment_type         VARCHAR(20),
  payment_installments INT,
  payment_value         NUMERIC(12,2),
  PRIMARY KEY (order_id, payment_sequential)
);

-- ── Değerlendirmeler (review) ──────────────────────────────────────────
CREATE TABLE IF NOT EXISTS order_reviews (
  review_id              VARCHAR(64) PRIMARY KEY,
  order_id               VARCHAR(64) NOT NULL REFERENCES orders(order_id),
  review_score            SMALLINT,
  review_comment_title    TEXT,
  review_comment_message  TEXT,
  review_creation_date    TIMESTAMP,
  review_answer_timestamp TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_reviews_order_id ON order_reviews(order_id);

-- ── Coğrafi konum (zip → lat/lng) ──────────────────────────────────────
CREATE TABLE IF NOT EXISTS geolocation (
  geolocation_zip_code_prefix VARCHAR(10),
  geolocation_lat              NUMERIC,
  geolocation_lng              NUMERIC,
  geolocation_city             VARCHAR(100),
  geolocation_state            VARCHAR(2)
);
CREATE INDEX IF NOT EXISTS idx_geo_zip ON geolocation(geolocation_zip_code_prefix);
