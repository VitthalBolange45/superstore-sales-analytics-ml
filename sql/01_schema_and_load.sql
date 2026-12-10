-- ============================================================================
-- Superstore Sales Analytics - Schema & Data Loading Script
-- Compatible with PostgreSQL (with minor adjustments for SQLite / MySQL)
-- Source dataset: data/superstore_cleaned.csv (9,994 order-line records)
-- ============================================================================

DROP TABLE IF EXISTS superstore_sales;

CREATE TABLE superstore_sales (
    row_id              INTEGER PRIMARY KEY,
    order_id            VARCHAR(20) NOT NULL,
    order_date          DATE NOT NULL,
    ship_date           DATE NOT NULL,
    ship_mode           VARCHAR(30) NOT NULL,
    customer_id         VARCHAR(20) NOT NULL,
    customer_name       VARCHAR(100) NOT NULL,
    segment             VARCHAR(30) NOT NULL,
    country             VARCHAR(50) NOT NULL,
    city                VARCHAR(60) NOT NULL,
    state               VARCHAR(50) NOT NULL,
    postal_code         INTEGER,
    region              VARCHAR(20) NOT NULL,
    product_id          VARCHAR(25) NOT NULL,
    category            VARCHAR(30) NOT NULL,
    sub_category        VARCHAR(30) NOT NULL,
    product_name        VARCHAR(200) NOT NULL,
    sales               NUMERIC(12, 4) NOT NULL,
    quantity            INTEGER NOT NULL,
    discount            NUMERIC(5, 2) NOT NULL,
    profit              NUMERIC(12, 4) NOT NULL,
    shipping_days       INTEGER NOT NULL,
    order_month         VARCHAR(7) NOT NULL,
    order_year          INTEGER NOT NULL,
    order_month_number  INTEGER NOT NULL,
    order_month_name    VARCHAR(15) NOT NULL,
    order_quarter       VARCHAR(2) NOT NULL,
    profit_margin_pct   NUMERIC(10, 4) NOT NULL
);

-- Indexes for common analytical filters and aggregations
CREATE INDEX idx_superstore_order_id ON superstore_sales (order_id);
CREATE INDEX idx_superstore_order_date ON superstore_sales (order_date);
CREATE INDEX idx_superstore_region ON superstore_sales (region);
CREATE INDEX idx_superstore_category ON superstore_sales (category, sub_category);
CREATE INDEX idx_superstore_segment ON superstore_sales (segment);

-- ----------------------------------------------------------------------------
-- Loading Data from data/superstore_cleaned.csv
-- ----------------------------------------------------------------------------
-- PostgreSQL (psql):
--   \copy superstore_sales FROM 'data/superstore_cleaned.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
--
-- SQLite (sqlite3):
--   .mode csv
--   .import --skip 1 data/superstore_cleaned.csv superstore_sales
