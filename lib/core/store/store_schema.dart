// Additive v5 migration. No existing business rows are rewritten.
const storeSchemaV5 = <String>[
  "ALTER TABLE sales ADD COLUMN store_name_snapshot TEXT",
  "ALTER TABLE sales ADD COLUMN store_phone_snapshot TEXT",
  "ALTER TABLE sales ADD COLUMN store_address_snapshot TEXT",
  "ALTER TABLE sales ADD COLUMN store_tax_snapshot TEXT",
  "ALTER TABLE sales ADD COLUMN currency_snapshot TEXT",
  "ALTER TABLE sale_items ADD COLUMN product_name_snapshot TEXT",
  "CREATE INDEX IF NOT EXISTS idx_retail_products_barcode ON products(barcode)",
  "CREATE INDEX IF NOT EXISTS idx_retail_sales_date ON sales(sale_date)",
  "CREATE INDEX IF NOT EXISTS idx_retail_items_sale ON sale_items(sale_id)",
  "CREATE INDEX IF NOT EXISTS idx_retail_movements_product ON inventory_movements(product_id)",
];
