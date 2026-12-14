import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/navigation_extensions.dart';

import '../../../../core/routing/routes.dart';
import '../../../../design_system/tokens/pernit_colors.dart';

import '../bloc/auth_session_cubit.dart';
import '../bloc/auth_session_state.dart';

class StartupScreen extends StatefulWidget {
  const StartupScreen({super.key});

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen> {
  late final Future<void> _brandDisplay;

  @override
  void initState() {
    super.initState();
    _brandDisplay = Future<void>.delayed(const Duration(milliseconds: 850));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AuthSessionCubit>().checkSession();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthSessionCubit, AuthSessionState>(
      listenWhen: (_, state) =>
          state is AuthSessionAuthenticated ||
          state is AuthSessionUnauthenticated,
      listener: (context, state) async {
        await _brandDisplay;
        if (!context.mounted ||
            context.read<AuthSessionCubit>().state != state) {
          return;
        }
        switch (state) {
          case AuthSessionAuthenticated(session: final session):
            context.pushNamedAndRemoveAll(Routes.home, arguments: session.user);
          case AuthSessionUnauthenticated():
            context.pushNamedAndRemoveAll(Routes.login);
          case AuthSessionInitial() || AuthSessionChecking():
            break;
        }
      },
      child: Scaffold(
        backgroundColor: PernitColors.surface,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 4,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: SizedBox(
                          width: 320,
                          child: Image.asset(
                            'assets/branding/bield_logo.png',
                            fit: BoxFit.contain,
                            semanticLabel: 'Bield ERP',
                          ),
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: SizedBox(
                      width: 64,
                      child: LinearProgressIndicator(
                        minHeight: 2,
                        borderRadius: BorderRadius.circular(1),
                        color: PernitColors.primary,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                      child: Image.asset(
                        'assets/branding/bield_silos.png',
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
