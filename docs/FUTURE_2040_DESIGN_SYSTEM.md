# V9.1.0 — نظام التصميم

`lib/core/theme/retail_design.dart`: shared typography scaling, contrast(), inkOn(), readableOn(), chips(), segments(), motion(), layout widths, RetailMetricBanner and RetailTrend. `lib/app.dart`: both real ThemeData builders use safe text scale, contrast-aware buttons, chips and selected rail/bar icons. Home and display previews explicitly resolve labels. Legacy controls with explicit colors and font sizes are not automatically guaranteed. 180ms/zero reduced-motion only where wired. The complete visual reference is not implemented; no screenshot/golden comparison.

Status: IMPLEMENTED_UNVERIFIED for Dart changes unless explicitly identified as a host-only TESTED_PASS. Flutter SDK, Dart SDK, Android SDK and PowerShell not available in this execution environment. No APK or device screenshots were produced.
