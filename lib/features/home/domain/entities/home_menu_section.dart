import 'package:equatable/equatable.dart';
import '../../../../core/constants/user_groups.dart';

enum HomeMenuSection {
  overview,
  rawInventory,
  productInventory,
  rawQuality,
  productQuality,
  production,
  rawMaterialEntry,
  purchaseOrders,
  salesOrders,
  purchaseInvoices,
  salesInvoices,
  accounts,
  settings,
}

class HomeMenuPolicy extends Equatable {
  final Set<String> groups;

  HomeMenuPolicy(List<String> groups)
    : groups = groups.map((group) => group.trim().toLowerCase()).toSet();

  bool get isAdmin => groups.contains('system admin');

  List<HomeMenuSection> visibleSections() {
    final sections = <HomeMenuSection>{HomeMenuSection.overview};

    if (isAdmin) {
      sections.addAll(const [
        HomeMenuSection.rawInventory,
        HomeMenuSection.productInventory,
        HomeMenuSection.rawQuality,
        HomeMenuSection.productQuality,
        HomeMenuSection.production,
        HomeMenuSection.rawMaterialEntry,
        HomeMenuSection.purchaseOrders,
        HomeMenuSection.salesOrders,
        HomeMenuSection.purchaseInvoices,
        HomeMenuSection.salesInvoices,
        HomeMenuSection.accounts,
        HomeMenuSection.settings,
      ]);
      return sections.toList(growable: false);
    }

    final hasInventory = UserGroups.inventoryRoles.any(
      (r) => groups.contains(r.toLowerCase()),
    );
    final hasQuality = UserGroups.qualityRoles.any(
      (r) => groups.contains(r.toLowerCase()),
    );
    final hasProduction = UserGroups.productionRoles.any(
      (r) => groups.contains(r.toLowerCase()),
    );
    final hasCommercial = UserGroups.commercialRoles.any(
      (r) => groups.contains(r.toLowerCase()),
    );
    final hasPurchases = UserGroups.purchasesRoles.any(
      (r) => groups.contains(r.toLowerCase()),
    );
    final hasSales = UserGroups.salesRoles.any(
      (r) => groups.contains(r.toLowerCase()),
    );
    final hasAccounting = UserGroups.accountingRoles.any(
      (r) => groups.contains(r.toLowerCase()),
    );

    if (hasInventory) {
      sections.addAll(const [
        HomeMenuSection.rawInventory,
        HomeMenuSection.productInventory,
      ]);
    }

    if (hasCommercial || hasInventory) {
      sections.addAll(const [
        HomeMenuSection.rawMaterialEntry,
        HomeMenuSection.purchaseOrders,
        HomeMenuSection.salesOrders,
      ]);
    }

    if (hasPurchases || hasAccounting) {
      sections.add(HomeMenuSection.purchaseInvoices);
    }

    if (hasSales || hasAccounting) {
      sections.add(HomeMenuSection.salesInvoices);
    }
    if (hasPurchases || hasSales || hasAccounting) {
      sections.add(HomeMenuSection.accounts);
    }

    if (hasQuality) {
      sections.addAll(const [
        HomeMenuSection.rawQuality,
        HomeMenuSection.productQuality,
      ]);
    }

    if (hasProduction) {
      sections.add(HomeMenuSection.production);
    }

    return sections.toList(growable: false);
  }

  @override
  List<Object?> get props => [groups];
}
