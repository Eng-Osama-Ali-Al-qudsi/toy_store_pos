// V9: additive credit-note history. No historical invoice totals are rewritten.
const retailSchemaV9 = <String>[
  "CREATE TABLE retail_purchase_returns (id INTEGER PRIMARY KEY, request_id TEXT NOT NULL UNIQUE, purchase_item_id INTEGER NOT NULL REFERENCES purchase_items(id), quantity INTEGER NOT NULL CHECK(typeof(quantity)='integer' AND quantity>0), amount_minor INTEGER NOT NULL CHECK(typeof(amount_minor)='integer' AND amount_minor>0 AND amount_minor<=9000000000000), currency TEXT NOT NULL, actor_id INTEGER NOT NULL REFERENCES users(id), reason TEXT NOT NULL CHECK(length(reason)>0), created_at TEXT NOT NULL)",
  "CREATE INDEX idx_retail_purchase_returns_item ON retail_purchase_returns(purchase_item_id,id)",
  "CREATE TRIGGER retail_purchase_return_limit BEFORE INSERT ON retail_purchase_returns WHEN NEW.quantity+COALESCE((SELECT SUM(quantity) FROM retail_purchase_returns WHERE purchase_item_id=NEW.purchase_item_id),0)>(SELECT quantity FROM purchase_items WHERE id=NEW.purchase_item_id) BEGIN SELECT RAISE(ABORT,'purchase return quantity exceeded'); END",
];
