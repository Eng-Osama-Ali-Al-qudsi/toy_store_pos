# V9.1.0 — حجم الخط

Root fix for TextStyle.apply assertion: `scaleStyle` only multiplies non-null sizes, preserving unspecified sizes, and `scaleTheme` enumerates 15 roles. No forced MediaQuery text-scale override. New test constructs real light/dark themes at 85/90/100/110/120 percent and checks inherited null size. Android system scaler and legacy explicit sizes at all widths still require rendered testing. No assertion-free startup claim.
