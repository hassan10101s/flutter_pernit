import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/navigation_extensions.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/routing/routes.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_action_icon_button.dart';
import '../../../../features/notifications/presentation/widgets/notification_badge_widget.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/presentation/bloc/logout_cubit.dart';
import '../../../auth/presentation/bloc/logout_state.dart';
import '../../domain/entities/home_menu_section.dart';
import '../widgets/home_desktop_menu.dart';
import '../widgets/home_desktop_section_header.dart';
import '../widgets/home_menu_section_presentation.dart';
import '../widgets/home_mobile_menu.dart';
import '../widgets/home_section_body.dart';

class HomeScreen extends StatefulWidget {
  final AuthUser user;
  final HomeMenuSection? initialSection;

  const HomeScreen({super.key, required this.user, this.initialSection});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  HomeMenuSection? _appliedInitialSection;

  void _selectSection(int index) {
    if (index == _selectedIndex) {
      return;
    }

    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sections = HomeMenuPolicy(widget.user.groups).visibleSections();
    if (_appliedInitialSection != widget.initialSection) {
      _selectedIndex = _indexForInitialSection(sections);
      _appliedInitialSection = widget.initialSection;
    }
    final selectedIndex = _selectedIndex.clamp(0, sections.length - 1).toInt();
    final selectedSection = sections[selectedIndex];

    return BlocConsumer<LogoutCubit, LogoutState>(
      listener: (context, state) {
        if (state is LogoutSuccess || state is LogoutFailure) {
          context.pushNamedAndRemoveAll(Routes.login);
        }
      },
      builder: (context, state) {
        final isLoggingOut = state is LogoutSubmitting;

        return LayoutBuilder(
          builder: (context, constraints) {
            final useDesktopMenu = constraints.maxWidth >= 760;

            if (useDesktopMenu) {
              return Scaffold(
                body: SafeArea(
                  child: Row(
                    children: [
                      HomeDesktopMenu(
                        sections: sections,
                        selectedIndex: selectedIndex,
                        isLoggingOut: isLoggingOut,
                        labelForSection: (section) =>
                            homeMenuLabelForSection(l10n, section),
                        iconForSection: homeMenuIconForSection,
                        onSelected: _selectSection,
                        onLogout: () => context.read<LogoutCubit>().logout(),
                      ),
                      const VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: PernitColors.border,
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            HomeDesktopSectionHeader(
                              title: homeMenuLabelForSection(
                                l10n,
                                selectedSection,
                              ),
                              icon: homeMenuIconForSection(selectedSection),
                              actions: [
                                NotificationBadgeWidget(
                                  onTap: () =>
                                      context.pushNamed(Routes.notifications),
                                ),
                              ],
                            ),
                            Expanded(
                              child: HomeSectionBody(
                                section: selectedSection,
                                sections: sections,
                                onOpenSection: (section) =>
                                    _selectSection(sections.indexOf(section)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                title: Text(homeMenuLabelForSection(l10n, selectedSection)),
                actions: [
                  NotificationBadgeWidget(
                    onTap: () => context.pushNamed(Routes.notifications),
                  ),
                  PernitActionIconButton(
                    tooltip: l10n.homeLogoutTooltip,
                    onPressed: isLoggingOut
                        ? null
                        : () => context.read<LogoutCubit>().logout(),
                    icon: Icons.logout_rounded,
                    foregroundColor: PernitColors.danger,
                    isLoading: isLoggingOut,
                  ),
                ],
              ),
              body: HomeSectionBody(
                section: selectedSection,
                sections: sections,
                onOpenSection: (section) =>
                    _selectSection(sections.indexOf(section)),
              ),
              bottomNavigationBar: HomeMobileMenu(
                sections: sections,
                selectedIndex: selectedIndex,
                labelForSection: (section) =>
                    homeMenuLabelForSection(l10n, section),
                iconForSection: homeMenuIconForSection,
                onSelected: _selectSection,
              ),
            );
          },
        );
      },
    );
  }

  int _indexForInitialSection(List<HomeMenuSection> sections) {
    final initialSection = widget.initialSection;
    if (initialSection == null) {
      return _selectedIndex.clamp(0, sections.length - 1).toInt();
    }
    final index = sections.indexOf(initialSection);
    return index < 0 ? 0 : index;
  }
}
