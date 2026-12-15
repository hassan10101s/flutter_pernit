import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/widgets/pernit_panel_header.dart';
import '../../../orders/presentation/bloc/purchase_list_cubit.dart';
import '../../../orders/presentation/bloc/sales_list_cubit.dart';
import '../../../orders/presentation/screens/purchase_list_screen.dart';
import '../../../orders/presentation/screens/sales_list_screen.dart';
import '../../../production/presentation/screens/production_screen.dart';
import '../../../quality/presentation/screens/production_quality_screen.dart';
import '../../../quality/presentation/screens/raw_material_quality_screen.dart';
import '../../../raw_material_entry/presentation/bloc/product_inventory_cubit.dart';
import '../../../raw_material_entry/presentation/screens/product_inventory_screen.dart';
import '../../../raw_material_entry/presentation/screens/raw_material_entry_screen.dart';
import '../../../raw_material_entry/presentation/screens/raw_material_inventory_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../purchase_invoices/presentation/screens/purchase_invoice_list_screen.dart';
import '../../../sales_invoices/presentation/screens/sales_invoice_list_screen.dart';
import '../screens/accounts_screen.dart';
import '../../domain/entities/home_menu_section.dart';
import 'home_dashboard.dart';

class HomeSectionBody extends StatelessWidget {
  final HomeMenuSection section;
  final List<HomeMenuSection> sections;
  final ValueChanged<HomeMenuSection> onOpenSection;

  const HomeSectionBody({
    super.key,
    required this.section,
    required this.sections,
    required this.onOpenSection,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (section == HomeMenuSection.overview) {
      return HomeDashboard(sections: sections, onOpenSection: onOpenSection);
    }

    if (section == HomeMenuSection.rawMaterialEntry) {
      return const RawMaterialEntryScreen();
    }

    if (section == HomeMenuSection.purchaseOrders) {
      return BlocProvider(
        create: (_) => sl<PurchaseListCubit>()..load(),
        child: const PurchaseListPanel(),
      );
    }

    if (section == HomeMenuSection.salesOrders) {
      return BlocProvider(
        create: (_) => sl<SalesListCubit>()..load(),
        child: const SalesListPanel(),
      );
    }

    if (section == HomeMenuSection.purchaseInvoices) {
      return const PurchaseInvoiceListScreen(embedded: true);
    }

    if (section == HomeMenuSection.salesInvoices) {
      return const SalesInvoiceListScreen(embedded: true);
    }
    if (section == HomeMenuSection.accounts) {
      return const AccountsScreen();
    }

    if (section == HomeMenuSection.rawInventory) {
      return const RawMaterialInventoryScreen();
    }

    if (section == HomeMenuSection.productInventory) {
      return BlocProvider(
        create: (_) => sl<ProductInventoryCubit>()..load(),
        child: const ProductInventoryPanel(),
      );
    }

    if (section == HomeMenuSection.rawQuality) {
      return const RawMaterialQualityScreen();
    }

    if (section == HomeMenuSection.productQuality) {
      return const ProductionQualityScreen();
    }

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(20.r),
        child: SingleChildScrollView(
          child: switch (section) {
            HomeMenuSection.settings => const SettingsScreen(),
            HomeMenuSection.production => const ProductionScreen(),
            _ => _PlaceholderPanel(
              title: _moduleTitle(l10n, section),
              icon: _moduleIcon(section),
            ),
          },
        ),
      ),
    );
  }

  IconData _moduleIcon(HomeMenuSection section) {
    return switch (section) {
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
      HomeMenuSection.overview ||
      HomeMenuSection.settings => Icons.apps_outlined,
    };
  }

  String _moduleTitle(AppLocalizations l10n, HomeMenuSection section) {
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
}

class _PlaceholderPanel extends StatelessWidget {
  final String title;
  final IconData icon;

  const _PlaceholderPanel({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PernitPanelHeader(
      icon: icon,
      title: title,
      subtitle: l10n.modulePlaceholder(title),
    );
  }
}
