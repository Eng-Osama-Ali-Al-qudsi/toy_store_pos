// V7 additions. Existing tables, amounts and product quantities are unchanged.
const retailSchemaV7 = <String>[
  "CREATE TABLE retail_field_history (id INTEGER PRIMARY KEY, field_id INTEGER NOT NULL REFERENCES retail_fields(id), product_id INTEGER REFERENCES products(id), event TEXT NOT NULL, before_value TEXT, after_value TEXT, actor_id INTEGER NOT NULL REFERENCES users(id), created_at TEXT NOT NULL)",
  "CREATE INDEX idx_retail_field_history ON retail_field_history(field_id, id)",
  "CREATE TABLE retail_held_carts (id TEXT PRIMARY KEY, user_id INTEGER NOT NULL REFERENCES users(id), label TEXT NOT NULL, payload TEXT NOT NULL, created_at TEXT NOT NULL)",
  "CREATE INDEX idx_retail_held_owner ON retail_held_carts(user_id, created_at)",
  "ALTER TABLE inventory_count_items ADD COLUMN counted INTEGER NOT NULL DEFAULT 1 CHECK(counted IN (0,1))",
  "ALTER TABLE inventory_count_items ADD COLUMN movement_checkpoint INTEGER",
  "CREATE INDEX idx_retail_count_lines ON inventory_count_items(inventory_count_id, product_id)",
  "CREATE INDEX idx_retail_movement_product ON inventory_movements(product_id, id)",
];
