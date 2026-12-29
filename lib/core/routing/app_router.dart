import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/domain/entities/auth_user.dart';
import '../../features/auth/presentation/bloc/auth_session_cubit.dart';
import '../../features/auth/presentation/bloc/auth_session_state.dart';
import '../../features/auth/presentation/bloc/login_cubit.dart';
import '../../features/auth/presentation/bloc/logout_cubit.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/startup_screen.dart';
import '../../features/home/domain/entities/home_menu_section.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/home/presentation/widgets/home_menu_section_presentation.dart';
import '../../features/home/presentation/widgets/home_mobile_menu.dart';
import '../../features/notifications/presentation/bloc/notification_cubit.dart';
import '../../features/notifications/presentation/screens/notification_screen.dart';
import '../../features/orders/orders_feature.dart';
import '../../features/orders/presentation/screens/bulk_raw_sale_screen.dart';
import '../../features/catalog/catalog_feature.dart';
import '../../features/production/production_feature.dart';
import '../../features/production/presentation/screens/production_screen.dart';
import '../../features/production/presentation/screens/production_silo_list_screen.dart';
import '../../features/production_lines/presentation/screens/production_line_list_screen.dart';
import '../../features/quality/presentation/screens/production_quality_screen.dart';
import '../../features/quality/presentation/product_quality_workflow_presentation.dart';
import '../../features/quality/presentation/screens/quality_screen.dart';
import '../../features/quality/presentation/screens/raw_material_quality_screen.dart';
import '../../features/payments/presentation/screens/payment_list_screen.dart';
import '../../features/purchase_invoices/presentation/screens/purchase_invoice_list_screen.dart';
import '../../features/purchase_invoices/domain/invoice_intake.dart';
import '../../features/purchase_invoices/presentation/screens/invoice_intake_screens.dart';
import '../../features/sales_invoices/presentation/screens/sales_invoice_list_screen.dart';
import '../../features/sales_invoices/presentation/screens/sales_invoice_detail_screen.dart';
import '../../features/sales_invoices/presentation/bloc/sales_invoice_detail_cubit.dart';
import '../../features/raw_material_entry/presentation/screens/raw_material_entry_screen.dart';
import '../../features/raw_material_entry/presentation/screens/raw_material_inventory_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/settings/presentation/screens/raw_storage_silo_form.dart';
import '../../design_system/tokens/pernit_colors.dart';
import '../localization/generated/app_localizations.dart';
import '../di/dependency_injection.dart';
import 'auth_guard.dart';
import 'access_denied_screen.dart';
import 'permission_guard.dart';
import 'route_requirements.dart';
import 'routes.dart';

class AppRouter {
  final AuthGuard _authGuard;
  final PermissionGuard _permissionGuard;

  const AppRouter(this._authGuard, this._permissionGuard);

  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final arguments = settings.arguments;
    final requirement = resolveRouteRequirement(settings.name, arguments);
    if (requirement != null) {
      final redirect = _authGuard.guard(requirement);
      if (redirect != null) {
        return MaterialPageRoute<void>(
          settings: const RouteSettings(name: Routes.login),
          builder: (_) => BlocProvider(
            create: (_) => sl<LoginCubit>(),
            child: const LoginScreen(),
          ),
        );
      }
      if (!_permissionGuard.allows(requirement)) {
        return MaterialPageRoute<void>(
          settings: const RouteSettings(name: Routes.accessDenied),
          builder: (_) => const AccessDeniedScreen(),
        );
      }
    }

    return switch (settings.name) {
      Routes.startup => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => BlocProvider.value(
          value: sl<AuthSessionCubit>(),
          child: const StartupScreen(),
        ),
      ),
      Routes.home => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) {
          final (user, initialSection) = switch (arguments) {
            final AuthUser user => (user, null),
            final _HomeRouteArguments args => (args.user, args.initialSection),
            _ => (null, null),
          };
          if (user == null) {
            return BlocProvider.value(
              value: sl<AuthSessionCubit>(),
              child: const StartupScreen(),
            );
          }

          return BlocProvider(
            create: (_) => sl<LogoutCubit>(),
            child: HomeScreen(user: user, initialSection: initialSection),
          );
        },
      ),
      Routes.login => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => BlocProvider(
          create: (_) => sl<LoginCubit>(),
          child: const LoginScreen(),
        ),
      ),
      Routes.accessDenied => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const AccessDeniedScreen(),
      ),
      Routes.rawMaterialEntry => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(
          settings.name,
          _standalonePage(const RawMaterialEntryScreen()),
        ),
      ),
      Routes.inventory => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(
          settings.name,
          _standalonePage(const RawMaterialInventoryScreen()),
        ),
      ),
      Routes.quality => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(
          settings.name,
          _scrollablePage(const QualityScreen(), padding: EdgeInsets.zero),
        ),
      ),
      Routes.rawMaterialQuality => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(
          settings.name,
          _standalonePage(const RawMaterialQualityScreen()),
        ),
      ),
      Routes.productionQuality => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(
          settings.name,
          _standalonePage(const ProductionQualityScreen()),
        ),
      ),
      Routes.productQualityWorkspace => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) {
          if (arguments case (int orderId, int batchId)) {
            return ProductQualityWorkspaceScreen(
              productionOrderId: orderId,
              batchId: batchId,
            );
          }
          if (arguments is! int) {
            return _withBottomMenu(
              Routes.productionQuality,
              _standalonePage(const ProductionQualityScreen()),
            );
          }
          return ProductQualityWorkspaceScreen(productionOrderId: arguments);
        },
      ),
      Routes.production => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(
          settings.name,
          _scrollablePage(const ProductionScreen()),
        ),
      ),
      Routes.payments => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(
          settings.name,
          _standalonePage(const PaymentListScreen()),
        ),
      ),
      Routes.purchaseInvoices => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(
          settings.name,
          _standalonePage(const PurchaseInvoiceListScreen()),
        ),
      ),
      Routes.salesInvoices => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(
          settings.name,
          _standalonePage(const SalesInvoiceListScreen()),
        ),
      ),
      Routes.settings => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(
          settings.name,
          _scrollablePage(const SettingsScreen()),
        ),
      ),
      Routes.notifications => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => BlocProvider(
          create: (_) => sl<NotificationCubit>(),
          child: _withBottomMenu(settings.name, const NotificationScreen()),
        ),
      ),
      Routes.purchaseOrders => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) =>
            _withBottomMenu(settings.name, const PurchaseListScreen()),
      ),
      Routes.purchaseOrderForm => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) {
          final orderId = arguments is int ? arguments : null;
          return _withBottomMenu(
            settings.name,
            PurchaseFormScreen(orderId: orderId),
          );
        },
      ),
      Routes.purchaseOrderDetail => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) {
          if (arguments is! int) {
            return _withBottomMenu(settings.name, const PurchaseListScreen());
          }
          return _withBottomMenu(
            settings.name,
            PurchaseDetailScreen(orderId: arguments),
          );
        },
      ),
      Routes.salesOrders => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(settings.name, const SalesListScreen()),
      ),
      Routes.bulkRawSale => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const BulkRawSaleScreen(),
      ),
      Routes.pendingPurchaseReceipts => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const PendingPurchaseReceiptsScreen(),
      ),
      Routes.externalSalesInvoice ||
      Routes.externalPurchaseInvoice => MaterialPageRoute<bool>(
        settings: settings,
        builder: (_) => ExternalInvoiceFormScreen(
          kind: settings.name == Routes.externalSalesInvoice
              ? ExternalInvoiceKind.sales
              : ExternalInvoiceKind.purchases,
        ),
      ),
      Routes.rawStorageSiloForm => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const RawStorageSiloForm(),
      ),
      Routes.salesInvoiceDetail => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) {
          if (arguments is! int || arguments <= 0) {
            return const SalesInvoiceListScreen();
          }
          return BlocProvider(
            create: (_) => sl<SalesInvoiceDetailCubit>()..load(arguments),
            child: SalesInvoiceDetailScreen(invoiceId: arguments),
          );
        },
      ),
      Routes.salesOrderForm => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) {
          final orderId = arguments is int ? arguments : null;
          return _withBottomMenu(
            settings.name,
            SalesFormScreen(orderId: orderId),
          );
        },
      ),
      Routes.salesOrderDetail => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) {
          if (arguments is! int) {
            return _withBottomMenu(settings.name, const SalesListScreen());
          }
          return _withBottomMenu(
            settings.name,
            SalesDetailScreen(orderId: arguments),
          );
        },
      ),
      Routes.salesOrderStatus => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) {
          if (arguments is! int) {
            return _withBottomMenu(settings.name, const SalesListScreen());
          }
          return _withBottomMenu(
            settings.name,
            SalesStatusScreen(orderId: arguments),
          );
        },
      ),
      Routes.products => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) =>
            _withBottomMenu(settings.name, const ProductListScreen()),
      ),
      Routes.productForm => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(
          settings.name,
          ProductFormScreen(productId: arguments is int ? arguments : null),
        ),
      ),
      Routes.formulas => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) =>
            _withBottomMenu(settings.name, const FormulaListScreen()),
      ),
      Routes.formulaForm => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(
          settings.name,
          FormulaFormScreen(formulaId: arguments is int ? arguments : null),
        ),
      ),
      Routes.productionOrders => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(
          settings.name,
          ProductionListScreen(
            siloTarget: arguments is SiloOrderTarget ? arguments : null,
          ),
        ),
      ),
      Routes.productionOrderDetail => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) {
          final target = arguments is (int, SiloOrderTarget) ? arguments : null;
          final orderId = arguments is int ? arguments : target?.$1;
          return _withBottomMenu(
            settings.name,
            orderId == null
                ? const ProductionCreateWorkflowScreen()
                : ProductionWorkflowScreen(
                    orderId: orderId,
                    siloTarget: target?.$2,
                  ),
          );
        },
      ),
      Routes.productionMaterials => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(
          settings.name,
          arguments is int
              ? ProductionWorkflowScreen(orderId: arguments)
              : const ProductionListScreen(),
        ),
      ),
      Routes.productionCurrent => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) =>
            _withBottomMenu(settings.name, const ProductionCurrentScreen()),
      ),
      Routes.packingSilos => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(
          settings.name,
          _standalonePage(
            PackingScreen(
              order: arguments is ProductionWorkflowOrder ? arguments : null,
            ),
          ),
        ),
      ),
      Routes.productionSilos => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(
          settings.name,
          _standalonePage(const ProductionSiloListScreen()),
        ),
      ),
      Routes.productionLines => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(
          settings.name,
          _standalonePage(const ProductionLineListScreen()),
        ),
      ),
      Routes.productionStatus => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _withBottomMenu(
          settings.name,
          arguments is int
              ? ProductionWorkflowScreen(orderId: arguments)
              : const ProductionListScreen(),
        ),
      ),
      _ => MaterialPageRoute<void>(
        settings: const RouteSettings(name: Routes.login),
        builder: (_) => BlocProvider(
          create: (_) => sl<LoginCubit>(),
          child: const LoginScreen(),
        ),
      ),
    };
  }

  Widget _standalonePage(
    Widget child, {
    EdgeInsetsGeometry padding = EdgeInsets.zero,
  }) {
    return Scaffold(
      backgroundColor: PernitColors.background,
      body: SafeArea(
        child: Padding(padding: padding, child: child),
      ),
    );
  }

  Widget _scrollablePage(
    Widget child, {
    EdgeInsetsGeometry padding = const EdgeInsets.all(20),
  }) {
    return Scaffold(
      backgroundColor: PernitColors.background,
      body: SafeArea(
        child: SingleChildScrollView(padding: padding, child: child),
      ),
    );
  }

  Widget _withBottomMenu(String? routeName, Widget child) {
    final authState = sl<AuthSessionCubit>().state;
    if (authState is! AuthSessionAuthenticated) {
      return child;
    }

    return _RouteBottomMenuShell(
      user: authState.session.user,
      currentRoute: routeName,
      child: child,
    );
  }
}

class _HomeRouteArguments {
  final AuthUser user;
  final HomeMenuSection initialSection;

  const _HomeRouteArguments({required this.user, required this.initialSection});
}

class _RouteBottomMenuShell extends StatelessWidget {
  final AuthUser user;
  final String? currentRoute;
  final Widget child;

  const _RouteBottomMenuShell({
    required this.user,
    required this.currentRoute,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sections = HomeMenuPolicy(user.groups).visibleSections();
    final selectedSection = _sectionForRoute(currentRoute);
    final selectedIndex = sections.indexOf(selectedSection);

    return Scaffold(
      backgroundColor: PernitColors.background,
      body: child,
      bottomNavigationBar: HomeMobileMenu(
        sections: sections,
        selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
        labelForSection: (section) => homeMenuLabelForSection(l10n, section),
        iconForSection: homeMenuIconForSection,
        onSelected: (index) => _openSection(context, sections[index]),
      ),
    );
  }

  void _openSection(BuildContext context, HomeMenuSection section) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      Routes.home,
      (_) => false,
      arguments: _HomeRouteArguments(user: user, initialSection: section),
    );
  }

  HomeMenuSection _sectionForRoute(String? routeName) {
    return switch (routeName) {
      Routes.inventory => HomeMenuSection.rawInventory,
      Routes.quality => HomeMenuSection.rawQuality,
      Routes.rawMaterialQuality => HomeMenuSection.rawQuality,
      Routes.productionQuality => HomeMenuSection.productQuality,
      Routes.productQualityWorkspace => HomeMenuSection.productQuality,
      Routes.production ||
      Routes.productionOrders ||
      Routes.productionOrderDetail ||
      Routes.productionMaterials ||
      Routes.productionCurrent ||
      Routes.packingSilos ||
      Routes.productionSilos ||
      Routes.productionLines ||
      Routes.productionStatus => HomeMenuSection.production,
      Routes.rawMaterialEntry => HomeMenuSection.rawMaterialEntry,
      Routes.purchaseOrders ||
      Routes.purchaseOrderForm ||
      Routes.purchaseOrderDetail ||
      Routes.payments ||
      Routes.purchaseInvoices => HomeMenuSection.purchaseInvoices,
      Routes.salesOrders ||
      Routes.salesOrderForm ||
      Routes.salesOrderDetail ||
      Routes.salesOrderStatus => HomeMenuSection.salesOrders,
      Routes.salesInvoices => HomeMenuSection.salesInvoices,
      Routes.settings ||
      Routes.products ||
      Routes.productForm ||
      Routes.formulas ||
      Routes.formulaForm => HomeMenuSection.settings,
      _ => HomeMenuSection.overview,
    };
  }
}
