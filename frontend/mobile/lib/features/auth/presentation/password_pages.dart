import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/feedback.dart';

class ForgotPasswordPage extends ConsumerWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _SingleFieldPage(
    title: 'Şifremi unuttum',
    message: 'E-postanı yaz, yeni şifre belirlemen için bir bağlantı gönderelim.',
    label: 'E-posta',
    action: 'Bağlantı gönder',
    keyboardType: TextInputType.emailAddress,
    validator: Validators.email,
    onSubmit: (value) => ref.read(authRepositoryProvider).sendPasswordReset(value),
    // Hesabın var olup olmadığı açıklanmaz.
    done: 'Bu adrese kayıtlı bir hesap varsa bağlantı gönderildi.',
  );
}

class NewPasswordPage extends ConsumerWidget {
  const NewPasswordPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _SingleFieldPage(
    title: 'Yeni şifre',
    message: 'Hesabın için yeni bir şifre belirle.',
    label: 'Yeni şifre',
    action: 'Şifreyi güncelle',
    obscure: true,
    validator: Validators.password,
    onSubmit: (value) => ref.read(authRepositoryProvider).updatePassword(value),
    done: 'Şifren güncellendi.',
  );
}

class _SingleFieldPage extends StatefulWidget {
  const _SingleFieldPage({
    required this.title,
    required this.message,
    required this.label,
    required this.action,
    required this.validator,
    required this.onSubmit,
    required this.done,
    this.keyboardType,
    this.obscure = false,
  });
  final String title, message, label, action, done;
  final String? Function(String?) validator;
  final Future<void> Function(String) onSubmit;
  final TextInputType? keyboardType;
  final bool obscure;

  @override
  State<_SingleFieldPage> createState() => _SingleFieldPageState();
}

class _SingleFieldPageState extends State<_SingleFieldPage> {
  final _form = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: SafeArea(
      child: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(Gap.page),
          children: [
            Text(widget.message, style: context.text.bodyLarge),
            const SizedBox(height: Gap.xl),
            TextFormField(
              controller: _controller,
              keyboardType: widget.keyboardType,
              obscureText: widget.obscure,
              validator: widget.validator,
              decoration: InputDecoration(labelText: widget.label),
            ),
            const SizedBox(height: Gap.xl),
            AsyncButton(
              label: widget.action,
              onPressed: () async {
                if (!_form.currentState!.validate()) return;
                await widget.onSubmit(_controller.text);
                if (!context.mounted) return;
                showMessage(context, widget.done);
                context.canPop() ? context.pop() : context.go('/home');
              },
            ),
          ],
        ),
      ),
    ),
  );
}
