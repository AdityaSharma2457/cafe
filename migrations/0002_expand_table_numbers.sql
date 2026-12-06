PRAGMA defer_foreign_keys = ON;

CREATE TABLE orders_new (
  id INTEGER PRIMARY KEY,
  table_number INTEGER NOT NULL CHECK (table_number BETWEEN 1 AND 11),
  customer_name TEXT NOT NULL DEFAULT '',
  notes TEXT NOT NULL DEFAULT '',
  total_paise INTEGER NOT NULL CHECK (total_paise > 0),
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'delivered')),
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  delivered_at TEXT
);

CREATE TABLE order_items_new (
  id INTEGER PRIMARY KEY,
  order_id INTEGER NOT NULL REFERENCES orders_new(id),
  dish_id INTEGER REFERENCES dishes(id) ON DELETE SET NULL,
  dish_name TEXT NOT NULL,
  quantity INTEGER NOT NULL CHECK (quantity BETWEEN 1 AND 99),
  unit_price_paise INTEGER NOT NULL CHECK (unit_price_paise > 0)
);

INSERT INTO orders_new (
  id, table_number, customer_name, notes, total_paise, status, created_at, delivered_at
)
SELECT id, table_number, customer_name, notes, total_paise, status, created_at, delivered_at
FROM orders;

INSERT INTO order_items_new (id, order_id, dish_id, dish_name, quantity, unit_price_paise)
SELECT id, order_id, dish_id, dish_name, quantity, unit_price_paise
FROM order_items;

DROP TABLE order_items;
DROP TABLE orders;
ALTER TABLE orders_new RENAME TO orders;
ALTER TABLE order_items_new RENAME TO order_items;
CREATE INDEX orders_status_created ON orders(status, created_at);
CREATE INDEX order_items_order ON order_items(order_id);
