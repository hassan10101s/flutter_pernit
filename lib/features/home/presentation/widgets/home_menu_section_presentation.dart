import 'package:flutter/material.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../domain/entities/home_menu_section.dart';

IconData homeMenuIconForSection(HomeMenuSection section) {
  return switch (section) {
    HomeMenuSection.overview => Icons.dashboard_outlined,
    HomeMenuSection.rawInventory => Icons.inventory_2_outlined,
    HomeMenuSection.productInventory => Icons.warehouse_outlined,
    HomeMenuSection.rawQuality => Icons.colorize_outlined,
    HomeMenuSection.productQuality => Icons.fact_check_outlined,
    HomeMenuSection.production => Icons.factory_outlined,
    HomeMenuSection.rawMaterialEntry => Icons.move_to_inbox_outlined,
    HomeMenuSection.purchaseOrders => Icons.shopping_cart_outlined,
    HomeMenuSection.salesOrders => Icons.point_of_sale_outlined,
    HomeMenuSection.purchaseInvoices => Icons.receipt_long_outlined,
    HomeMenuSection.salesInvoices => Icons.request_quote_outlined,
    HomeMenuSection.accounts => Icons.account_balance_wallet_outlined,
    HomeMenuSection.settings => Icons.settings_outlined,
  };
}

String homeMenuLabelForSection(AppLocalizations l10n, HomeMenuSection section) {
  return switch (section) {
    HomeMenuSection.overview => l10n.menuOverview,
    HomeMenuSection.rawInventory => l10n.inventoryRawWarehouseTab,
    HomeMenuSection.productInventory => l10n.inventoryProductWarehouseTab,
    HomeMenuSection.rawQuality => l10n.qualityRawMaterialsTitle,
    HomeMenuSection.productQuality => l10n.qualityProductionTitle,
    HomeMenuSection.production => l10n.menuProduction,
    HomeMenuSection.rawMaterialEntry => l10n.rawMaterialEntryTitle,
    HomeMenuSection.purchaseOrders => l10n.purchaseOrdersTitle,
    HomeMenuSection.salesOrders => l10n.salesOrdersTitle,
    HomeMenuSection.purchaseInvoices => l10n.purchaseInvoicesTitle,
    HomeMenuSection.salesInvoices => l10n.salesInvoicesTitle,
    HomeMenuSection.accounts => 'الحسابات',
    HomeMenuSection.settings => l10n.menuSettings,
  };
}
