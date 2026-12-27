import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/config/app_config.dart';
import '../../../app/providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/brand.dart';
import '../../../shared/widgets/feedback.dart';
import 'auth_controller.dart';

/// Oturum gerektiren bir işlemden önce çağrılır; misafirse giriş ekranını açar.
Future<bool> ensureSignedIn(BuildContext context, WidgetRef ref) async {
  if (ref.read(currentUserProvider) != null) return true;
  await context.push('/login');
  return context.mounted && ref.read(currentUserProvider) != null;
}

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.go('/home');

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    await ref.read(authRepositoryProvider).signIn(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    // Google dönüşü dahil her oturum açılışında ekran kapanır.
    ref.listen(currentUserProvider, (_, user) {
      if (user != null && (ModalRoute.of(context)?.isCurrent ?? false)) _close();
    });
    final config = ref.watch(appConfigProvider);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Form(
          key: _form,
          child: AutofillGroup(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.xl),
              children: [
                const Align(alignment: Alignment.centerLeft, child: BrandLogo(size: 30)),
                const SizedBox(height: Gap.xl),
                Text('Hoş geldin', style: context.text.headlineMedium),
                const SizedBox(height: Gap.xs),
                Text(
                  'Yorum yazmak, favori eklemek ve işletmeni tanıtmak için giriş yap.',
                  style: context.text.bodyMedium?.copyWith(color: context.colors.textSecondary),
                ),
                if (config.isDemo) ...[const SizedBox(height: Gap.lg), const _DemoNotice()],
                const SizedBox(height: Gap.xl),
                if (config.googleAuthEnabled) ...[
                  AsyncButton(
                    label: 'Google ile devam et',
                    outlined: true,
                    icon: Icons.account_circle_outlined,
                    onPressed: ref.read(authRepositoryProvider).signInWithGoogle,
                  ),
                  const SizedBox(height: Gap.lg),
                ],
                TextFormField(
                  key: const Key('email'),
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  validator: Validators.email,
                  decoration: const InputDecoration(labelText: 'E-posta'),
                ),
                const SizedBox(height: Gap.md),
                TextFormField(
                  key: const Key('password'),
                  controller: _password,
                  obscureText: _hidden,
                  autofillHints: const [AutofillHints.password],
                  validator: (v) => (v ?? '').isEmpty ? 'Şifreni gir.' : null,
                  decoration: InputDecoration(
                    labelText: 'Şifre',
                    suffixIcon: IconButton(
                      tooltip: _hidden ? 'Şifreyi göster' : 'Şifreyi gizle',
                      onPressed: () => setState(() => _hidden = !_hidden),
                      icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.push('/forgot-password'),
                    child: const Text('Şifremi unuttum'),
                  ),
                ),
                const SizedBox(height: Gap.sm),
                AsyncButton(key: const Key('login_submit'), label: 'E-posta ile giriş yap', onPressed: _submit),
                const SizedBox(height: Gap.md),
                OutlinedButton(onPressed: () => context.push('/register'), child: const Text('Hesap oluştur')),
                const SizedBox(height: Gap.sm),
                TextButton(onPressed: _close, child: const Text('Misafir olarak devam et')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(Gap.md),
    decoration: BoxDecoration(color: context.colors.warningSurface, borderRadius: BorderRadius.circular(Radii.sm)),
    child: Text(
      'Demo modu: herhangi bir e-posta ve şifreyle girebilirsin. Bilgiler cihazda kalır, uygulama kapanınca silinir.',
      style: context.text.bodySmall?.copyWith(color: context.colors.warning),
    ),
  );
}
