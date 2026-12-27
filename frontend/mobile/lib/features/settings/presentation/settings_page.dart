import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/config/app_config.dart';
import '../../../app/providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/services/external_launcher.dart';
import '../../../core/services/location_service.dart';
import '../../../shared/widgets/feedback.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../profile/presentation/profile_controller.dart';
import '../../profile/presentation/profile_page.dart';
import '../preferences.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    if (!await confirm(
      context,
      title: 'Hesabını sil',
      message: 'Profilin, favorilerin ve yorumların kalıcı olarak silinir. Sahibi olduğun işletmeler yayından kalkar, iletişim bilgileri ve fotoğrafları silinir. Bu işlem geri alınamaz.',
      action: 'Hesabımı sil',
      destructive: true,
    )) {
      return;
    }
    try {
      await ref.read(authRepositoryProvider).deleteAccount();
      if (!context.mounted) return;
      showMessage(context, 'Hesabın silindi.');
      context.go('/home');
    } catch (e) {
      if (context.mounted) showFailure(context, e);
    }
  }

  Future<void> _openLegal(BuildContext context, WidgetRef ref, String url) async {
    if (url.isEmpty) return showMessage(context, 'Bu metin henüz yayınlanmadı.');
    try {
      await ref.read(externalLauncherProvider).open(Uri.parse(url));
    } catch (e) {
      if (context.mounted) showFailure(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final prefs = ref.watch(preferencesProvider);
    final profile = ref.watch(profileProvider).value;
    final config = ref.watch(appConfigProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, Gap.xl),
        children: [
          if (user != null) ...[
            const _Heading('Hesap'),
            ListTile(
              leading: const Icon(Icons.person_outline_rounded),
              title: const Text('Profili düzenle'),
              onTap: () => context.push('/edit-profile'),
            ),
          ],
          const _Heading('Tercihler'),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Memleket ve yaşadığım yer'),
            subtitle: Text([prefs.hometown?.label, prefs.residence?.label].nonNulls.join(' · ')),
            onTap: () => context.push('/places'),
          ),
          ListTile(
            leading: const Icon(Icons.dark_mode_outlined),
            title: const Text('Görünüm'),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: Gap.sm),
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: ThemeMode.light, label: Text('Açık')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Koyu')),
                  ButtonSegment(value: ThemeMode.system, label: Text('Telefon')),
                ],
                selected: {prefs.themeMode},
                onSelectionChanged: (s) => ref.read(preferencesProvider.notifier).setThemeMode(s.first),
              ),
            ),
          ),
          const _Heading('Gizlilik'),
          if (profile != null)
            SwitchListTile(
              value: profile.showHometown,
              onChanged: (v) async {
                try {
                  await ref.read(profileProvider.notifier).save(profile.copyWith(showHometown: v));
                } catch (e) {
                  if (context.mounted) showFailure(context, e);
                }
              },
              secondary: const Icon(Icons.visibility_outlined),
              title: const Text('Memleketimi yorumlarımda göster'),
            ),
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: const Text('Konum izni'),
            subtitle: const Text('Konumun yalnızca mesafe hesabı için kullanılır, kaydedilmez.'),
            onTap: () => ref.read(locationServiceProvider).openSettings(),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Gizlilik ve aydınlatma metni'),
            onTap: () => _openLegal(context, ref, config.privacyPolicyUrl),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Kullanım koşulları'),
            onTap: () => _openLegal(context, ref, config.termsUrl),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: const Text('Lisanslar'),
            subtitle: const Text('Harita: OpenFreeMap, © OpenMapTiles, © OpenStreetMap katkıcıları'),
            onTap: () => showLicensePage(context: context, applicationName: 'BizimOralı'),
          ),
          if (user != null) ...[
            const _Heading('Oturum'),
            ListTile(
              leading: const Icon(Icons.logout_rounded),
              title: const Text('Çıkış yap'),
              onTap: () => signOutWithConfirm(context, ref),
            ),
            ListTile(
              key: const Key('delete_account'),
              leading: Icon(Icons.delete_outline_rounded, color: context.scheme.error),
              title: Text('Hesabımı sil', style: context.text.titleSmall?.copyWith(color: context.scheme.error)),
              onTap: () => _deleteAccount(context, ref),
            ),
          ],
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.xl, Gap.lg, Gap.xs),
    child: Text(text, style: context.text.labelLarge?.copyWith(color: context.scheme.primary)),
  );
}
