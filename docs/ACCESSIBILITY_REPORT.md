# V9.1.0 — إمكانية الوصول

Source: explicit contrast choices, state-aware selection, shared safe scale, readable icon indicator, semantic label for picker and chart, minimum size for common buttons. Disabled appearance and full screen-reader order, focus, dynamic type with all widths, long labels and legacy styles remain unverified. Arabic/English added where modified only; no complete localization claim.

---

## Historical documentation (V9 and earlier; not current acceptance evidence)

# V9 current status — source release candidate; NOT production approved
- Adaptive mode uses luminance-based 4.5:1 target on upgraded opaque surfaces and legacy primary with white ink. Default mode still validates previous dark-primary policy. ColorScheme semantic error/secondary/tertiary foregrounds adjusted; focus outlines and min 48 logical targets for common buttons. No global text-scale override; font preference multiplies theme text sizes, platform scaling still applies.
- RetailStatus live-region and selectable detail, bounded scrolling, selected dialog scrolling and responsive workspace. New component test exercises 320x500 and 1100x700, light/dark, 1.8 system text scaling, RTL bounded form; NOT RUN. No TalkBack, high contrast or all-screen overflow inspection executed. Legacy fixed font sizes/colors and layout constraints remain. Do not claim WCAG compliance or full device accessibility.
- Test dark/light extremes including #FFFFFF and #000000 in adaptive mode, legacy rejection retained. New Dart tests not executed here.
