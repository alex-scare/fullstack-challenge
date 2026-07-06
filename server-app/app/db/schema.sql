PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS stores (
    store_id TEXT PRIMARY KEY,
    display_name TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS items (
    item_number INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    category TEXT NOT NULL,
    is_bio INTEGER NOT NULL DEFAULT 0,
    purchase_price REAL,
    suggested_retail_price REAL
);

CREATE TABLE IF NOT EXISTS inventory (
    store_id TEXT NOT NULL REFERENCES stores(store_id),
    item_number INTEGER NOT NULL REFERENCES items(item_number),
    day TEXT NOT NULL,
    quantity REAL NOT NULL,
    PRIMARY KEY (store_id, item_number, day)
);

CREATE TABLE IF NOT EXISTS orderable_items (
    store_id TEXT NOT NULL REFERENCES stores(store_id),
    item_number INTEGER NOT NULL REFERENCES items(item_number),
    ordering_day TEXT NOT NULL,
    delivery_day TEXT NOT NULL,
    purchase_price REAL,
    suggested_retail_price REAL,
    profit_margin REAL,
    tags TEXT,
    category TEXT,
    PRIMARY KEY (store_id, item_number, ordering_day)
);

CREATE TABLE IF NOT EXISTS order_recommendations (
    store_id TEXT NOT NULL REFERENCES stores(store_id),
    item_number INTEGER NOT NULL REFERENCES items(item_number),
    ordering_day TEXT NOT NULL,
    delivery_day TEXT NOT NULL,
    recommended_quantity INTEGER NOT NULL,
    PRIMARY KEY (store_id, item_number, ordering_day)
);

CREATE TABLE IF NOT EXISTS ingestion_runs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    source_filename TEXT,
    source_size_bytes INTEGER,
    source_checksum TEXT,
    entity TEXT NOT NULL,
    processed_rows INTEGER NOT NULL DEFAULT 0,
    failed_rows INTEGER NOT NULL DEFAULT 0,
    duplicate_rows INTEGER NOT NULL DEFAULT 0,
    warning_rows INTEGER NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS idx_inventory_store_day
    ON inventory (store_id, day);

CREATE INDEX IF NOT EXISTS idx_orderable_items_store_ordering_day
    ON orderable_items (store_id, ordering_day);

CREATE INDEX IF NOT EXISTS idx_order_recommendations_store_ordering_day
    ON order_recommendations (store_id, ordering_day);

CREATE INDEX IF NOT EXISTS idx_order_recommendations_store_day_item
    ON order_recommendations (store_id, ordering_day, item_number);
