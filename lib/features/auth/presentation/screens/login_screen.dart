import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/navigation_extensions.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/routing/routes.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/forms/pernit_text_field.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/tokens/pernit_font_weights.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../bloc/login_cubit.dart';
import '../bloc/login_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _hidden = true;
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<LoginCubit, LoginState>(
      listener: (context, state) {
        if (state is LoginSuccess) {
          context.pushReplacementNamed(
            Routes.home,
            arguments: state.session.user,
          );
        }

        if (state is LoginFailure) {
          PernitFeedback.error(
            context,
            FailureMessageLocalizer.messageForFailure(l10n, state.failure),
          );
        }
      },
      builder: (context, state) {
        final failure = state is LoginFailure ? state.failure : null;
        final isSubmitting = state is LoginSubmitting;

        return Scaffold(
          body: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [PernitColors.primarySurface, PernitColors.surface],
              ),
            ),
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final showArtwork =
                      constraints.maxHeight >= 720 &&
                      MediaQuery.viewInsetsOf(context).bottom == 0;
                  return Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: _buildForm(l10n, failure, isSubmitting),
                        ),
                      ),
                      if (showArtwork)
                        Image.asset(
                          'assets/branding/bield_silos.png',
                          width: constraints.maxWidth.clamp(0, 620).toDouble(),
                          height: constraints.maxHeight * .26,
                          alignment: Alignment.bottomCenter,
                          cacheWidth: 1080,
                          excludeFromSemantics: true,
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildForm(
    AppLocalizations l10n,
    Failure? failure,
    bool isSubmitting,
  ) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 440),
        padding: EdgeInsets.all(
          MediaQuery.sizeOf(context).width < 360 ? 16 : 24,
        ),
        decoration: BoxDecoration(
          color: PernitColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: PernitColors.borderMuted),
          boxShadow: const [
            BoxShadow(
              color: PernitColors.shadowMuted,
              blurRadius: 28,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Image.asset(
                  'assets/branding/bield_logo.png',
                  width: 154,
                  height: 48,
                  excludeFromSemantics: true,
                ),
              ),
              verticalSpace(24),
              Text(
                l10n.loginTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: PernitColors.primaryDark,
                  fontWeight: PernitFontWeights.bold,
                ),
              ),
              verticalSpace(8),
              Text(
                l10n.loginSubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: PernitColors.textMuted,
                  height: 1.4,
                ),
              ),
              verticalSpace(26),
              PernitTextField(
                controller: _usernameController,
                label: l10n.usernameLabel,
                hint: l10n.usernameHint,
                prefixIcon: Icons.person_outline_rounded,
                errorText: _fieldErrorText(l10n, failure, 'username'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.usernameRequired;
                  }
                  return null;
                },
              ),
              verticalSpace(16),
              PernitTextField(
                controller: _passwordController,
                label: l10n.passwordLabel,
                hint: l10n.passwordHint,
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: _hidden,
                suffixIcon: IconButton(
                  tooltip: _hidden ? l10n.showPassword : l10n.hidePassword,
                  icon: Icon(
                    _hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () => setState(() => _hidden = !_hidden),
                ),
                textInputAction: TextInputAction.done,
                errorText: _fieldErrorText(l10n, failure, 'password'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.passwordRequired;
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _submit(context),
              ),
              verticalSpace(24),
              PernitButton(
                borderRadius: 14,
                label: isSubmitting ? l10n.loggingInButton : l10n.loginButton,
                isLoading: isSubmitting,
                onPressed: () => _submit(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    context.read<LoginCubit>().login(
      username: _usernameController.text,
      password: _passwordController.text,
    );
  }

  String? _fieldErrorText(
    AppLocalizations l10n,
    Failure? failure,
    String fieldName,
  ) {
    final fieldErrors = failure?.fieldErrors[fieldName];
    if (fieldErrors == null || fieldErrors.isEmpty) {
      return null;
    }

    return switch (fieldErrors.first) {
      'usernameRequired' => l10n.usernameRequired,
      'passwordRequired' => l10n.passwordRequired,
      _ => FailureMessageLocalizer.messageForFailure(l10n, failure!),
    };
  }
}
