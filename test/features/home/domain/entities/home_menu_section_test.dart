import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/features/home/domain/entities/home_menu_section.dart';

void main() {
  test('admin groups see settings and core operation tabs', () {
    final sections = HomeMenuPolicy(const ['System Admin']).visibleSections();

    expect(sections, contains(HomeMenuSection.overview));
    expect(sections, contains(HomeMenuSection.rawInventory));
    expect(sections, contains(HomeMenuSection.productInventory));
    expect(sections, contains(HomeMenuSection.rawQuality));
    expect(sections, contains(HomeMenuSection.productQuality));
    expect(sections, contains(HomeMenuSection.production));
    expect(sections, contains(HomeMenuSection.rawMaterialEntry));
    expect(sections, contains(HomeMenuSection.purchaseOrders));
    expect(sections, contains(HomeMenuSection.salesOrders));
    expect(sections, contains(HomeMenuSection.settings));
  });

  test(
    'standard user sees overview only until backend group meaning is defined',
    () {
      final sections = HomeMenuPolicy(const [
        'Standard User',
      ]).visibleSections();

      expect(sections, contains(HomeMenuSection.overview));
      expect(sections, isNot(contains(HomeMenuSection.rawInventory)));
      expect(sections, isNot(contains(HomeMenuSection.productInventory)));
      expect(sections, isNot(contains(HomeMenuSection.rawQuality)));
      expect(sections, isNot(contains(HomeMenuSection.productQuality)));
      expect(sections, isNot(contains(HomeMenuSection.settings)));
    },
  );

  test('specific business groups see only their matching menu', () {
    final sections = HomeMenuPolicy(const ['Quality Manager']).visibleSections();

    expect(sections, contains(HomeMenuSection.overview));
    expect(sections, contains(HomeMenuSection.rawQuality));
    expect(sections, contains(HomeMenuSection.productQuality));
    expect(sections, isNot(contains(HomeMenuSection.rawInventory)));
    expect(sections, isNot(contains(HomeMenuSection.productInventory)));
    expect(sections, isNot(contains(HomeMenuSection.settings)));
  });

  test('inventory group can access raw material entry and both warehouses', () {
    final sections = HomeMenuPolicy(const ['Inventory Manager']).visibleSections();

    expect(sections, contains(HomeMenuSection.rawMaterialEntry));
    expect(sections, contains(HomeMenuSection.purchaseOrders));
    expect(sections, contains(HomeMenuSection.salesOrders));
    expect(sections, contains(HomeMenuSection.rawInventory));
    expect(sections, contains(HomeMenuSection.productInventory));
  });

  test('commercial group can access commercial sections', () {
    final sections = HomeMenuPolicy(
      const ['Purchases Manager'],
    ).visibleSections();

    expect(sections, contains(HomeMenuSection.rawMaterialEntry));
    expect(sections, contains(HomeMenuSection.purchaseOrders));
    expect(sections, contains(HomeMenuSection.salesOrders));
    expect(sections, isNot(contains(HomeMenuSection.rawInventory)));
    expect(sections, isNot(contains(HomeMenuSection.productInventory)));
  });
}
