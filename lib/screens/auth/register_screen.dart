import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/feedback.dart';
import '../../widgets/max_width.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _website = TextEditingController();
  final _openedAt = DateTime.now();
  bool _acceptedTerms = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    _website.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_website.text.isNotEmpty ||
        DateTime.now().difference(_openedAt) < const Duration(seconds: 2)) {
      AppSnackbar.error(context, 'تعذر التحقق من الطلب. حاول مرة أخرى.');
      return;
    }
    if (!_acceptedTerms) {
      AppSnackbar.error(context, 'يجب الموافقة على شروط الخدمة وسياسة الخصوصية.');
      return;
    }
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      _name.text.trim(),
      _email.text.trim(),
      _password.text,
    );
    if (!mounted) return;
    if (ok) {
      // Resume the gated flow we came from, else land on the app shell.
      if (Navigator.canPop(context)) {
        Navigator.pop(context, true);
      } else {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.home,
          (_) => false,
        );
      }
    } else {
      AppSnackbar.error(context, auth.error ?? 'Could not create account.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            0,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: MaxWidthBox(
            maxWidth: 560,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Create your account', style: text.displaySmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Join the community and start planning.',
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppTextField(
                    controller: _name,
                    label: 'Full name',
                    hint: 'Maya Rivera',
                    prefixIcon: Icons.person_outline_rounded,
                    textInputAction: TextInputAction.next,
                    validator: Validators.name,
                    maxLength: 80,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    controller: _email,
                    label: 'Email',
                    hint: 'you@example.com',
                    prefixIcon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: Validators.email,
                    maxLength: 254,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    controller: _password,
                    label: 'Password',
                    hint: '8+ characters with upper, lower and number',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscure: true,
                    validator: Validators.password,
                    maxLength: 128,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    controller: _confirm,
                    label: 'Confirm password',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscure: true,
                    validator: (v) =>
                        Validators.confirmPassword(v, _password.text),
                    maxLength: 128,
                  ),
                  Offstage(
                    offstage: true,
                    child: TextFormField(
                      controller: _website,
                      autofillHints: const [],
                      keyboardType: TextInputType.url,
                    ),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _acceptedTerms,
                    onChanged: (value) => setState(() => _acceptedTerms = value ?? false),
                    title: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text('أوافق على '),
                        TextButton(onPressed: () => launchUrl(Uri.base.resolve('/terms.html')), child: const Text('شروط الخدمة')),
                        const Text(' و'),
                        TextButton(onPressed: () => launchUrl(Uri.base.resolve('/privacy.html')), child: const Text('سياسة الخصوصية')),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Consumer<AuthProvider>(
                    builder: (_, auth, _) => AppButton(
                      'Create account',
                      loading: auth.busy,
                      onPressed: _submit,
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
