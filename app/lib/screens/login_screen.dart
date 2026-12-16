import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/app_input_field.dart';
import '../widgets/password_input_field.dart';
import '../widgets/app_button.dart';
import '../routes.dart';

import 'package:kyron_design_system/kyron_design_system.dart';

import '../providers/auth_provider.dart';
import '../config/legal_links.dart';
import '../services/app_browser.dart';
import '../services/google_sign_in_flow.dart';
import '../services/platform_support.dart';
import '../utils/validators.dart';
import '../widgets/google_button.dart';
import '../widgets/kyron_app_bar.dart';

import '../l10n/app_localizations.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _isLoading = false;
  bool _googleBusy = false;

  /// Lets go of the spinner if a Google sign-in that succeeded never moved
  /// the app on -- the profile could not be fetched, say.
  Timer? _stuck;

  /// Whether Google can be offered here at all. Only where the browser's
  /// redirect can come back: the welcome screen explains the rest.
  bool get _googleHere => PlatformSupport.current.authRedirect;

  @override
  void dispose() {
    _stuck?.cancel();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// An account made with "Continue with Google" has no password, so this
  /// screen used to be a dead end for it: the way back in was a button on
  /// the screen before, under a label that read like it was for new
  /// accounts. The same flow as the welcome screen's.
  Future<void> _google() async {
    if (_googleBusy || _isLoading) return;
    setState(() => _googleBusy = true);
    var signedIn = false;
    try {
      switch (await continueWithGoogle(ref)) {
        case GoogleFlowEnd.signedIn:
          // main.dart adopts the session and takes the app to its root,
          // this screen with it. The spinner stays until it does.
          signedIn = true;
        case GoogleFlowEnd.dismissed:
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(context).ui(
                    'googleSignInCancelled',
                    'Google sign-in was cancelled.',
                  ),
                ),
              ),
            );
          }
        case GoogleFlowEnd.inBrowser:
          break;
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).couldNotOpenGoogleSignIn('$error'),
            ),
            backgroundColor: KyronTheme.errorPink,
            duration: const Duration(seconds: 6),
          ),
        );
      }
    } finally {
      if (mounted) {
        if (signedIn) {
          _stuck = Timer(const Duration(seconds: 20), () {
            if (mounted) setState(() => _googleBusy = false);
          });
        } else {
          setState(() => _googleBusy = false);
        }
      }
    }
  }

  Future<void> _submit() async {
    if (_isLoading || _googleBusy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);

    // Use authNotifier instead of AuthRepository directly
    final authNotifier = ref.read(authNotifierProvider.notifier);
    final success = await authNotifier.login(
      _email.text.trim(),
      _password.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      // CRITICAL FIX: Navigate to home with cleared stack
      Navigator.pushNamedAndRemoveUntil(context, Routes.home, (_) => false);
    } else {
      final l10n = AppLocalizations.of(context);
      final message = switch (authNotifier.loginError) {
        'email_not_confirmed' => l10n.checkEmailConfirm,
        'over_request_rate_limit' => 'Please wait a minute and try again.',
        _ when authNotifier.loginDelay.blocked => 'Please wait and try again.',
        _ when _googleHere =>
          '${l10n.loginFailed}\n${l10n.ui('ui_login_google_hint', 'Signed up with Google? Use Sign in with Google instead.')}',
        _ => l10n.loginFailed,
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: KyronAppBar(
        title: Text(AppLocalizations.of(context).signInToKyron),
      ),
      body: Padding(
        padding: const EdgeInsets.all(SpacingTokens.space20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),

              AppInputField(
                hint: AppLocalizations.of(context).email,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),

              const SizedBox(height: 12),

              PasswordInputField(
                controller: _password,
                validator: (v) => (v?.length ?? 0) < 6
                    ? AppLocalizations.of(context).passwordTooShort
                    : null,
              ),

              const SizedBox(height: 12),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(Routes.forgot),
                  child: Text(AppLocalizations.of(context).forgotPassword),
                ),
              ),

              const SizedBox(height: 12),

              AppButton(
                label: AppLocalizations.of(context).login,
                onTap: _submit,
                isLoading: _isLoading,
                enabled: !_googleBusy,
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: Divider(
                      thickness: 0.5,
                      color: KyronTheme.darkTextSecondary.withOpacity(0.3),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      AppLocalizations.of(context).or,
                      style: TextStyle(
                        color: KyronTheme.darkTextSecondary.withOpacity(0.6),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Divider(
                      thickness: 0.5,
                      color: KyronTheme.darkTextSecondary.withOpacity(0.3),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              if (_googleHere) ...[
                GoogleButton(
                  key: const ValueKey('login-google'),
                  action: GoogleAction.signIn,
                  onTap: _isLoading ? null : _google,
                  isLoading: _googleBusy,
                ),
                const SizedBox(height: 12),
              ],

              TextButton(
                onPressed: () => Navigator.of(context).pushNamed(Routes.signup),
                child: Text(AppLocalizations.of(context).createAccount),
              ),

              const Spacer(),

              // Updated Terms & Privacy section using RichText with tappable spans
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  text:
                      '${AppLocalizations.of(context).byContinuingAgreeTerms} ',
                  style: Theme.of(context).textTheme.bodyMedium,
                  children: [
                    TextSpan(
                      text: AppLocalizations.of(context).terms,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: KyronTheme.accent,
                            decoration: TextDecoration.underline,
                          ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          AppBrowser.open(
                            context,
                            LegalLinks.terms,
                            title: LegalLinks.termsTitle,
                          );
                        },
                    ),
                    TextSpan(
                      text: ' ${AppLocalizations.of(context).and} ',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    TextSpan(
                      text: AppLocalizations.of(context).privacyPolicy,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: KyronTheme.accent,
                            decoration: TextDecoration.underline,
                          ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          AppBrowser.open(
                            context,
                            LegalLinks.privacy,
                            title: LegalLinks.privacyTitle,
                          );
                        },
                    ),
                    TextSpan(
                      text: '.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
