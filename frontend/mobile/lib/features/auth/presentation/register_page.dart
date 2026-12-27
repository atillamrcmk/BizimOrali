import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/config/app_config.dart';
import '../../../app/providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/errors/failure.dart';
import '../../../core/services/external_launcher.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/feedback.dart';
import '../domain/auth.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _accepted = false;
  late final _terms = TapGestureRecognizer()..onTap = () => _open(ref.read(appConfigProvider).termsUrl);
  late final _privacy = TapGestureRecognizer()..onTap = () => _open(ref.read(appConfigProvider).privacyPolicyUrl);

  @override
  void dispose() {
    for (final c in [_name, _email, _password]) {
      c.dispose();
    }
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  void _open(String url) {
    if (url.isEmpty) return showMessage(context, 'Bu metin henüz yayımlanmadı.');
    ref.read(externalLauncherProvider).open(Uri.parse(url)).catchError((Object e) {
      if (mounted) showFailure(context, e);
    });
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (!_accepted) throw const ValidationFailure('Devam etmek için koşulları onaylamalısın.');
    final result = await ref.read(authRepositoryProvider).signUp(_email.text, _password.text, _name.text);
    if (!mounted) return;
    if (result == SignUpResult.confirmationEmailSent) {
      showMessage(context, 'Doğrulama bağlantısı e-postana gönderildi.');
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final link = TextStyle(color: context.scheme.primary, fontWeight: FontWeight.w700);
    return Scaffold(
      appBar: AppBar(title: const Text('Hesap oluştur')),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(Gap.page),
            children: [
              TextFormField(
                key: const Key('register_name'),
                textInputAction: TextInputAction.next,
                controller: _name,
                maxLength: 50,
                textCapitalization: TextCapitalization.words,
                validator: (v) => Validators.required(v, label: 'Görünen ad'),
                decoration: const InputDecoration(
                  labelText: 'Görünen ad',
                  helperText: 'Yorumlarında bu ad görünür. Takma ad kullanabilirsin.',
                  counterText: '',
                ),
              ),
              const SizedBox(height: Gap.lg),
              TextFormField(
                key: const Key('register_email'),
                textInputAction: TextInputAction.next,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: Validators.email,
                decoration: const InputDecoration(labelText: 'E-posta'),
              ),
              const SizedBox(height: Gap.lg),
              TextFormField(
                key: const Key('register_password'),
                controller: _password,
                obscureText: true,
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.password,
                decoration: const InputDecoration(labelText: 'Şifre', helperText: 'En az 8 karakter, harf ve rakam.'),
              ),
              const SizedBox(height: Gap.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    key: const Key('register_terms'),
                    value: _accepted,
                    onChanged: (v) => setState(() => _accepted = v ?? false),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: Gap.md),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: 'Kullanım Koşulları', style: link, recognizer: _terms),
                            const TextSpan(text: '\'nı kabul ediyorum ve '),
                            TextSpan(text: 'Gizlilik Politikası', style: link, recognizer: _privacy),
                            const TextSpan(text: '\'nı okudum.'),
                          ],
                        ),
                        style: context.text.bodyMedium,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.xl),
              AsyncButton(key: const Key('register_submit'), label: 'Hesap oluştur', onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
