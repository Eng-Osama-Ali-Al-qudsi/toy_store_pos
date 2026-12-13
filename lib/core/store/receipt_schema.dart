// V11: nullable snapshots, no fabricated historical presentation values.
const receiptSchemaV11 = <String>[
  "ALTER TABLE sales ADD COLUMN receipt_footer_snapshot TEXT",
  "ALTER TABLE sales ADD COLUMN receipt_terms_snapshot TEXT",
  "ALTER TABLE sales ADD COLUMN receipt_template_snapshot TEXT",
  "ALTER TABLE sales ADD COLUMN receipt_logo_snapshot TEXT",
];
