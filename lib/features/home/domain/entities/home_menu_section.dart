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
        HomeMenuSection.settings,
      ]);
      return sections.toList(growable: false);
    }

    final hasInventory = UserGroups.inventoryRoles
        .any((r) => groups.contains(r.toLowerCase()));
    final hasQuality = UserGroups.qualityRoles
        .any((r) => groups.contains(r.toLowerCase()));
    final hasProduction = UserGroups.productionRoles
        .any((r) => groups.contains(r.toLowerCase()));
    final hasCommercial = UserGroups.commercialRoles
        .any((r) => groups.contains(r.toLowerCase()));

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
