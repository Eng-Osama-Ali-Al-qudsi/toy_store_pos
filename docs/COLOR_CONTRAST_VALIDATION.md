# V9.1.0 — اختبارات التباين

RetailDesign chooses black or white by relative luminance; readableOn interpolates desired color toward higher contrast ink until 4.5:1. Dart test `v91_experience_test.dart` constructs both real theme builders over extreme colors and uses rendered RichText for selected/unselected/disabled ChoiceChip and ActionChip. Not executed. WCAG target 4.5:1 for normal enabled text, disabled exemptions; 3:1 visual controls and all legacy explicit styles not comprehensively measured. Host check validates source wiring only.
