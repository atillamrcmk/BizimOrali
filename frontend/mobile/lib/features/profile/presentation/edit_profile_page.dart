import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/services/image_service.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/feedback.dart';
import '../../reviews/presentation/review_widgets.dart';
import '../domain/profile.dart';
import 'profile_controller.dart';

class EditProfilePage extends ConsumerWidget {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Profili düzenle')),
      body: profile.value != null
          ? _Form(profile: profile.requireValue!)
          : profile.hasError
          ? StateMessage.failure(profile.error!, onRetry: () => ref.invalidate(profileProvider))
          : const Center(child: CircularProgressIndicator()),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.profile});
  final Profile profile;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.displayName);
  late final _bio = TextEditingController(text: widget.profile.bio);
  late bool _showHometown = widget.profile.showHometown;

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _changeAvatar() async {
    final image = await ref.read(imageServiceProvider).pick(ImagePreset.avatar);
    if (image == null) return;
    await ref.read(profileProvider.notifier).changeAvatar(image);
    if (mounted) showMessage(context, 'Fotoğrafın güncellendi.');
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await ref
        .read(profileProvider.notifier)
        .save(
          widget.profile.copyWith(
            displayName: _name.text.trim(),
            bio: _bio.text.trim().isEmpty ? null : _bio.text.trim(),
            showHometown: _showHometown,
          ),
        );
    if (!mounted) return;
    showMessage(context, 'Profilin kaydedildi.');
    context.pop();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(Gap.page),
        children: [
          Center(
            child: UserAvatar(name: widget.profile.displayName, path: widget.profile.avatarPath, size: 96),
          ),
          const SizedBox(height: Gap.md),
          Center(
            child: AsyncButton(
              label: 'Fotoğrafı değiştir',
              icon: Icons.photo_camera_outlined,
              outlined: true,
              onPressed: _changeAvatar,
            ),
          ),
          const SizedBox(height: Gap.xl),
          TextFormField(
            controller: _name,
            maxLength: 50,
            validator: (v) => Validators.required(v, label: 'Ad'),
            decoration: const InputDecoration(labelText: 'Görünen ad'),
          ),
          const SizedBox(height: Gap.sm),
          TextFormField(
            controller: _bio,
            maxLength: 300,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Hakkımda (isteğe bağlı)', alignLabelWithHint: true),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _showHometown,
            onChanged: (v) => setState(() => _showHometown = v),
            title: const Text('Memleketimi yorumlarımda göster'),
            subtitle: const Text('Kapalıyken memleketini yalnızca sen görürsün.'),
          ),
          const SizedBox(height: Gap.lg),
          AsyncButton(label: 'Kaydet', onPressed: _save),
        ],
      ),
    ),
  );
}
