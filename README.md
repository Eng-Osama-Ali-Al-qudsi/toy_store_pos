<div align="center">

# UNIVERSAL DYNAMIC RETAIL POS

### Intelligent Retail & Financial Management Platform

**From Toy Store POS to a Dynamic Universal Retail System**

![Version](https://img.shields.io/badge/Version-9.1.1-success)
![Flutter](https://img.shields.io/badge/Flutter-3.47.2-02569B)
![Dart](https://img.shields.io/badge/Dart-3.13.2-0175C2)
![SQLite](https://img.shields.io/badge/Database-SQLite-003B57)
![Tests](https://img.shields.io/badge/Local_Tests-59_Passed-success)
![Analysis](https://img.shields.io/badge/Local_Analysis-0_Issues-success)
![Status](https://img.shields.io/badge/Status-Release_Candidate-orange)

**OQ | Developer**

CODE. CREATE. IMPACT.

</div>

---

## Project Overview

Universal Dynamic Retail POS is a modular Flutter-based
retail management application evolved from the original
Toy Store POS project.

It integrates retail operations, point of sale, inventory,
financial transactions, customer credit, user permissions,
store customization and backup workflows.

## Engineering Highlights

| Metric | Value |
| --- | --- |
| Application version | 9.1.1+15 |
| Dart source files | 134 |
| Test source files | 16 |
| Local Flutter tests passed | 59 |
| Local analyzer issues | 0 |
| Changed files before publishing documentation | 254 |
| Insertions before publishing documentation | 17,648 |
| Deletions before publishing documentation | 2,619 |

## Core Features

- Dynamic retail management and store identity.
- Point of sale, discounts, taxes and mixed payments.
- Inventory, product variants and batch tracking.
- Financial journals and reconciliation.
- Customer credit and collection workflows.
- Supplier and purchase management.
- Role-based access control and authentication.
- Encrypted backup and recovery.
- Customizable receipts and appearance.
- Arabic localization and adaptive interfaces.

## Technology Stack

| Layer | Technology |
| --- | --- |
| Application | Flutter |
| Language | Dart |
| State Management | Provider |
| Database | SQLite |
| Architecture | Modular / Feature-first extensions |
| Security | Secure Storage, RBAC, Cryptography |
| Testing | Flutter Test, SQLite FFI |

## Project Architecture

    lib/
    +-- core/
    |   +-- auth/
    |   +-- database/
    |   +-- rbac/
    |   +-- store/
    |   +-- theme/
    +-- features/
    |   +-- retail/
    |       +-- data/
    |       +-- domain/
    |       +-- presentation/
    +-- modules/
    |   +-- manager/
    |   +-- worker/
    +-- shared/

## Development Evolution

| Version | Development Focus |
| --- | --- |
| V1 | Original POS foundation |
| V2 | Dynamic retail architecture |
| V3 | Security and operational workflows |
| V4 | Financial journal and batch inventory |
| V5 | Advanced checkout and mixed payments |
| V6 | Dynamic customization and catalog transfer |
| V7 | Customer credit and collections |
| V8 | User experience transformation |
| V9 | Adaptive presentation and receipt workflows |
| V9.1 | Appearance and permission improvements |
| V9.1.1 | Engineering stabilization and verification |

The historical versions above are documented milestones,
not reconstructed Git commits.

## Getting Started

    flutter pub get
    flutter analyze
    flutter test
    flutter run

## Engineering Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Development Changelog](docs/CHANGELOG.md)
- [Database Schema](docs/DATABASE_SCHEMA.md)
- [Financial Engine](docs/FINANCIAL_ENGINE.md)
- [Dynamic Retail Engine](docs/DYNAMIC_ENGINE.md)
- [Design System](docs/DESIGN_SYSTEM.md)
- [Security Report](docs/SECURITY_REPORT.md)
- [Screen Inventory](docs/COMPLETE_SCREEN_INVENTORY.md)
- [Latest Local Verification](docs/VERIFICATION_V911_LOCAL.md)
- [Remaining Issues](docs/REMAINING_ISSUES.md)
- [Arabic User Guide](docs/USER_GUIDE_AR.md)

## Release Status

V9.1.1 is a verified source release candidate.

Local static analysis and 59 Flutter tests passed.
Production approval, signed distribution and physical
device acceptance are separate verification gates.

---

## Additional Engineering Documentation

The original README content is retained below.
Historical verification statements may be superseded
by the latest local verification report.

---

# Universal Dynamic Retail POS V9.1.1 (+15)

إصدار إصلاحي فقط مبني على V9.1.0: تصحيح تركيب منتقي الألوان وحوار المحافظ، أربع ملاحظات const، واختبار معاينة تخصيص العرض والإلغاء. لا وظائف تجارية أو ترحيلات أو اعتماديات جديدة. 75/75 فحوص مضيف ناجحة (منها فحص بنيوي وليس مترجم Dart)، 59 اختبار Flutter متوقعًا؛ لم يُشغّل Flutter هنا. اقرأ `docs/STABILIZATION_V911.md` و`docs/REMAINING_ISSUES.md`.

الفحص المحلي: `powershell -NoProfile -ExecutionPolicy Bypass -File .\VERIFY_AND_BUILD.ps1` — ينسق الملفات المعدلة ويشغل التحليل الصارم والاختبارات والبناء. استخدم نسخة مستقلة وبيانات تجريبية ولا تحذف تطبيق المتجر الحالي.

---

## Historical record (not current verification evidence)

# Universal Dynamic Retail POS V9.1.0 (+14)

حزمة المصدر الكاملة بعد استكمال التعديلات الممكنة ضمن V9.1.0. ليست إغلاقًا كاملًا أو اعتمادًا للإنتاج. إصلاح التباين والخط، منتقي HSV، 12 قالبًا، حضور متعدد، صلاحيات الآجل والتحصيل للعامل، سجل الجلسات ومبيعات المستخدم، تحسينات مالية وأيقونة Android. V11 دون ترحيل جديد؛ جميع الاختبارات القديمة محفوظة؛ 73/73 اختبار مضيف ناجح و58 اختبار Flutter متوقع غير مشغل هنا. اقرأ docs/FINAL_REQUIREMENTS_MATRIX.md وdocs/REMAINING_ISSUES.md.

الفحص المحلي: `powershell -NoProfile -ExecutionPolicy Bypass -File .\VERIFY_AND_BUILD.ps1` — استخدم نسخة مستقلة وبيانات تجريبية. لا تحذف التطبيق أو تستبدل بياناتك الفعلية قبل التحقق.

---

# Universal Dynamic Retail POS V9.0.0 (+13)
تطوير فعلي على V8: تحسينات الواجهات والتباين التكيفي والتخصيص ومعاينة PDF، وتجميد إعدادات عرض الفاتورة في V11. 69/69 اختبار مضيف ناجح؛ 49 اختبار Flutter سابق محفوظ و5 جديدة لم تُشغّل. لا ادعاء بإغلاق التصميم الكامل أو الجاهزية التجارية. راجع docs/FINAL_CLOSURE_MATRIX.md وdocs/REMAINING_ISSUES.md.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\VERIFY_AND_BUILD.ps1
```

---
# Universal Dynamic Retail POS V8.0.0 (+12)
تطوير مصدر فعلي على V7.0.1 المصحح: حفظ تقدم الإعداد دون كلمات المرور، إعداد وحدة ومحفظة صفرية، تنقل متجاوب، حجم الخط ومشاركة PDF، توقيع Release خارجي. 66 اختبار مضيف ناجح؛ 44 اختبار Flutter سابق و5 جديدة لم تشغّل في V8 هنا. قاعدة V10 والاعتماديات والمحركات المالية والمخزنية محفوظة. لا APK ولا اعتماد تجاري. راجع docs/FINAL_CLOSURE_MATRIX.md وdocs/REMAINING_ISSUES.md.

---
# Universal Dynamic Retail POS V7.0.1 (+11)
إصدار إصلاحي محدود، لا خصائص تجارية جديدة. سجل V7.0.0 على جهاز المستخدم: تحليل بلا ملاحظات، 43 اختبارًا ناجحًا واختبار واجهة واحد فاشل، بناء APK ناجح. تم إصلاح مسار الاختبار باستخدام مفاتيح ثابتة وإعادة التمرير والتحقق من المعاينة والإلغاء دون حفظ. قاعدة البيانات V10 والمحركات والاعتماديات محفوظة. 63/63 اختبار مضيف ناجح؛ 44 اختبار Flutter محفوظة، لم تُشغّل في بيئة الإصدار الجديد. لا APK ولا اعتماد تجاري. راجع `docs/STABILIZATION_V701.md` و`docs/REMAINING_ISSUES.md`.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\VERIFY_AND_BUILD.ps1
```
السكربت يشغّل الاختبار المحدد والفحص الكامل والبناء، ويحفظ السجلات. `-Format` اختياري؛ لا تستخدمه قبل مطابقة البصمات إذا أردت التحقق من المصدر كما سُلّم. استخدم نسخة متجر مستقلة ولا تستبدل بياناتك الفعلية قبل القبول.

---

## Historical record — superseded where applicable

# Universal Dynamic Retail POS V7.0.0 (+10)
حزمة تطوير مصدرية غير معتمدة للإنتاج. اعتمدت على V6.0.0 الذي اجتاز التحليل الصارم والاختبارات 37/37 والبناء على جهاز المستخدم. أضيف البيع الآجل والدفعة المقدمة والحد والاستحقاق وسندات القبض وكشف العميل والمرتجع الآجل ضمن المحركات الأصلية، مع مؤشرات الدين ورسالة الفاتورة القابلة للتخصيص. ترحيل V10 إضافي، معرف التطبيق واسم toy_store.db والاعتماديات ثابتة. 63 اختبار مضيف ناجح؛ 44 اختبار Flutter متوقع (37 محفوظة و7 جديدة) ولم تشغّل هنا. لا APK. لا اعتماد للإنتاج قبل التحقق المحلي، ولا إغلاق كامل للمحاسبة/العملات/الأرقام التسلسلية/XLSX/جميع الواجهات. اقرأ `docs/FINAL_CLOSURE_MATRIX.md` و`docs/REMAINING_ISSUES.md` و`docs/CUSTOMER_CREDIT_TESTS.md`.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\VERIFY_AND_BUILD.ps1 -Format
```
أضف `-HostTests` عند توفر Python ومتطلبات الاختبارات الموروثة. لا تستبدل V6 أو بيانات المتجر الحقيقية. اختبر الترحيل والبيع الآجل والسداد والمرتجع والنسخ المشفر على متجر منفصل. بعد نجاح البناء: `build/app/outputs/flutter-apk/app-debug.apk`. نتائج الفحص في `verification_logs`.

---

## Historical V6 README
# Universal Dynamic Retail POS V6.0.0 (+9)
نسخة مصدر تطويرية غير معتمدة للإنتاج. المرجع V5 اجتاز التحليل والاختبارات الـ31 والبناء على جهاز المستخدم؛ V6 أضاف تخصيص العرض والتنقل، معاينة الإعداد، استيراد وتصدير دليل المنتجات CSV، وميزان الحركات المرحلة. 58 اختبار مضيف ناجح؛ 37 اختبار Dart موجودة ولم تشغّل في هذه البيئة. لا APK مرفق. لا ترحيل جديد؛ قاعدة V9 ومعرف التطبيق والاعتماديات محفوظة. راجع `docs/REMAINING_ISSUES.md` و`docs/FINAL_REQUIREMENTS_MATRIX.md`.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\VERIFY_AND_BUILD.ps1 -Format
```

من المنتجات: زر الاستيراد/التصدير؛ من الإعدادات: تخصيص العرض والتنقل؛ من دفتر القيود: ميزان الحركات. اختبر على نسخة بيانات اصطناعية قبل تحديث الهاتف التجاري. لا تحذف التطبيق الحالي.

---

## Historical V5 README
# Universal Dynamic Retail POS V5.0.0 (+8)

**حزمة تطوير متكاملة جزئيًا — غير معتمدة للإنتاج.** مبنية على V4.1.1 الذي أثبت سجل جهاز المستخدم نجاح التحليل الصارم والاختبارات 25/25 وبناء APK. الإصدار الجديد يربط خصم الفاتورة والضريبة الإضافية بعد الخصم والدفع المختلط (نقد ومحفظة واحدة) بمسارات البيع والمرتجعات والقيود والتقارير، ويربط الجرد بالدفتر المحاسبي، ويحسن إعداد المتجر ولوحة التحكم وترتيب قائمة المزيد. لا تغيير في معرف التطبيق أو اسم قاعدة البيانات أو مخطط V9. 55 اختبار مضيف ناجح؛ 31 اختبار Dart متوقع (25 موروثة و6 جديدة)، لم تُشغّل هنا. لا APK جديد. النواقص المالية والتجارية والتصميمية مستمرة، راجع التقارير.

## الفحص المحلي الآمن

افتح مجلد النسخة المستقلة ثم:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\VERIFY_AND_BUILD.ps1 -Format
```

الفحص يتحقق من الإصدار 5.0.0+8 ويحتفظ بسجلات كل أمر. لإضافة اختبارات المضيف استخدم `-HostTests` إن كان Python مثبتًا. لا تغير أدوات البناء الناجحة ولا تحذف ذاكرة Pub أو التطبيق الأصلي. استخدم متجرًا تجريبيًا ونسخة بيانات منفصلة حتى نجاح الاختبارات؛ لا تستبدل قاعدة بيانات متجر حقيقية. بعد نجاح البناء ستجد `build/app/outputs/flutter-apk/app-debug.apk`؛ تحقق من التوقيع قبل التحديث. أرسل ZIP الأحدث في `verification_logs` مع `results.csv` عند الحاجة. اقرأ `docs/FINAL_REQUIREMENTS_MATRIX.md` و`docs/REMAINING_ISSUES.md` و`docs/PRODUCTION_READINESS_REPORT.md`.


---

## Historical V4.1.1 README

# Universal Dynamic Retail POS V4.1.1 (+7)

**إصدار إصلاحي فقط — غير معتمد للإنتاج بعد.** مبني على V4.1.0. معالجة مصدرية لمواضع 161 ملاحظة في المحلل، وتثبيت اعتمادَي الاختبارات `sqflite_common_ffi: 2.3.5` و`sqlite3: 2.9.4`. تم الحفاظ على V9 وجميع معرّفات التطبيق وملفات الترحيل وإعدادات Android وiOS وقواعد التحليل. لا حذف لوظائف أو اختبارات ولا خصائص جديدة. 52 اختبار مضيف ناجح، لا نتائج Flutter أو APK جديدة.

## الفحص على Windows

افتح هذه النسخة المستقلة، ثم نفّذ الأمر التالي (لا يزيل التطبيق أو بيانات المتجر):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\VERIFY_AND_BUILD.ps1 -Format
```

الفحص يتحقق من الإصدار 4.1.1+7، ويعيد حل الاعتماديات ويثبت نسخ FFI من lockfile الناتج، ويسجل التحليل الصارم والاختبارات والبناء. يخرج برمز غير صفر عند الفشل. ستجد المخرجات وملف ZIP داخل `verification_logs`. أرسل ZIP الأحدث مع ملف `results.csv` إذا ظهرت أخطاء. لا حاجة إلى حذف Pub Cache أو ترقية Gradle. ملف lock الموروث لم يُحل هنا ويجب تحديثه عبر pub get. راجع `docs/VERIFIED_BASELINE.md` و`docs/ANALYZER_DIAGNOSTIC_MAP.tsv` و`docs/FLUTTER_ANALYSIS_REMEDIATION.md` و`docs/REGRESSION_TEST_REPORT.md`.

---

## Historical V4.1.0 record — superseded where applicable

# Universal Dynamic Retail POS V4.1.0 (+6)

**Source release candidate — NOT production approved.** تطوير مباشر فوق V4.0.0. Flutter + Provider + sqflite، SQLite V9، معرّف `com.toystore.toy_store_pos` واسم `toy_store.db` كما هما. لا APK ولا نتيجة Flutter لهذه النسخة؛ لا يوجد SDK Flutter/Dart/Android هنا. لا تغيّر نسخة المستخدم الحقيقية قبل اختبار ترحيل وتوقيع وتكامل مستقل.

## ما تغير فعليًا
- إشعار دائن لمشتريات آجلة مستلمة ومقيدة في V8 فما بعد؛ يربط السطر والمخزون والدفعة الأصلية والدين والمورد والقيد ضمن معاملة واحدة، ويترك قيمة الفاتورة الأصلية دون تغيير. لا استرداد نقدي ولا تجاوز الدين المتبقي. رفض التكلفة أو القيود غير المطابقة. شاشة التفاصيل وتقرير المشتريات والمطابقة متصلة به.
- كشف حركة حساب محاسبي بالصفحات، ونتيجة الحركات المصنفة حسب العملة، لا ميزان مراجعة أو قائمة دخل مكتملة ولا رصيد افتتاحي مفترض.
- إصلاح خطر تصفير أرصدة المورد عند تعديل بيانات التواصل؛ حراسة صلاحيات إضافية على الموردين والمشتريات ودفعاتهم والمستخدمين وقراءة المرتجع. ليست RBAC شاملة.
- تحديث سعر بيع جميع المتغيرات النشطة وحد إعادة الطلب اختياريًا، وتوليد باركود داخلي فريد للمتغيرات الجديدة أو الناقصة فقط. لا تغيير كميات أو أسعار الفواتير التاريخية.
- تفضيلات مركزية للخط (Cairo/النظام) والخلفية وثيم الجداول والتنقل. لا إعادة تصميم جميع الواجهات أو ترجمة كاملة.
- نسخ V9 مشفرة مع قراءة V6/V7/V8؛ تنظيف صور الاستعادة الفاشلة وفحص قيد إشعار المورد؛ اختبارات Dart/FFI تستخدم الخدمات الفعلية، مكتوبة غير مشغلة.
- تحديث 9 استخدامات DropdownButtonFormField القديمة، إزالة default غير قابل للوصول، حراسة دورة حياة مسارات محددة. لا تغيير analysis_options.yaml أو إخفاء الملاحظات.

## تشغيل وفحص محلي على Windows
افتح مجلد هذه النسخة المستقلة. ملف الفحص يتحقق من اسم المشروع والإصدار، ويسجل المخرجات ورموز الخروج لكل مرحلة في مجلد مستقل؛ التحليل يتعامل مع warnings وinfos كفشل، وتُشغّل الاختبارات والبناء مستقلين بعد حل الاعتماديات. `-Format` اختياري ويعدّل ملفات هذه النسخة فقط. لا يمسح المشروع أو البيانات. لا تثبّت فوق نسخة المتجر الفعلية.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\VERIFY_AND_BUILD.ps1 -Format
```

اختبارات المضيف الاختيارية (Python + cryptography):

```powershell
python -m unittest discover -s tools -p 'verify_*.py' -v
```

راجع `docs/VERIFIED_BASELINE.md` (سجل V4 المرفق يعود لمشروع آخر)، `docs/FLUTTER_ANALYSIS_REMEDIATION.md`، `docs/FINAL_REQUIREMENTS_MATRIX.md`، `docs/REGRESSION_TEST_REPORT.md`، `docs/PRODUCTION_READINESS_REPORT.md`. لا تستخدم تقرير الحركات الجزئي بديلًا عن المحاسبة المعتمدة. بناء Release يستخدم إعداد التوقيع الموروث debug؛ يجب إعداد المفتاح الأصلي قبل أي نشر أو تحديث حقيقي. لا يوجد مفتاح توقيع مرفق.
