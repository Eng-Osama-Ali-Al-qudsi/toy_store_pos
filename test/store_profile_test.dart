import 'package:flutter_test/flutter_test.dart';
import 'package:toy_store_pos/core/store/store_profile.dart';
import 'package:toy_store_pos/core/store/business_preset.dart';

void main() {
  test('profile round trips persisted settings', () {
    const profile = StoreProfile(name: 'متجر الأحذية', businessType: 'shoes', primaryHex: '243B55', phone: '123',description:'تجربة',cardRadius:24,buttonRadius:8);
    final actual = StoreProfile.fromSettings(profile.toSettings());
    expect(actual.name, profile.name);
    expect(actual.businessType, 'shoes');
    expect(actual.primaryHex, '243B55');
    expect(actual.description,'تجربة');
    expect(actual.cardRadius,24);
    expect(actual.buttonRadius,8);
    expect(actual.validate(), isNull);
  });
  test('invalid and low contrast colors rejected', () {
    expect(const StoreProfile(primaryHex: 'FFFFFF').validate(), isNotNull);
    expect(const StoreProfile(primaryHex: 'oops').validate(), isNotNull);
    expect(const StoreProfile(primaryHex: '#243B55').validate(), isNull);
  });
  test('custom business and ten presets', () {
    expect(BusinessPreset.all.length, 10);
    expect(const StoreProfile(businessType: 'custom').validate(), isNotNull);
    expect(const StoreProfile(businessType: 'custom', customType: 'قرطاسية').validate(), isNull);
  });
  test('V4.1 appearance preferences persist and old profiles keep defaults', () {
    const original=StoreProfile(fontChoice:'system',surfaceChoice:'soft');
    final restored=StoreProfile.fromSettings(original.toSettings());
    expect(restored.fontChoice,'system');
    expect(restored.fontFamily,isNull);
    expect(restored.surfaceChoice,'soft');
    expect(StoreProfile.fromSettings({}).fontChoice,'cairo');
    expect(StoreProfile.fromSettings({'brand_font':'bad','brand_surface':'bad'}).surfaceChoice,'default');
  });
}
