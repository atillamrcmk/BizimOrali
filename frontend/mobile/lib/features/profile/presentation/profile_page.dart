import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../shared/widgets/feedback.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/login_page.dart';
import '../../reviews/presentation/review_widgets.dart';
import '../../settings/preferences.dart';
import 'profile_controller.dart';

Future<void> signOutWithConfirm(BuildContext context, WidgetRef ref) async {
  if (!await confirm(context, title: 'Çıkış yap', message: 'Hesabından çıkmak istiyor musun?', action: 'Çıkış yap')) {
    return;
  }
  try {
    await ref.read(authRepositoryProvider).signOut();
  } catch (e) {
    if (context.mounted) showFailure(context, e);
  }
}

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final prefs = ref.watch(preferencesProvider);

    /// Giriş isteyen satırlar misafiri önce giriş ekranına götürür.
    Future<void> openPrivate(String path) async {
      if (await ensureSignedIn(context, ref) && context.mounted) context.push(path);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, Gap.xl),
        children: [
          if (user == null) const _GuestHeader() else const _UserHeader(),
          const SizedBox(height: Gap.lg),
          Card(
            child: Column(
              children: [
                _Row(
                  icon: Icons.home_outlined,
                  title: 'Memleketim',
                  value: prefs.hometown?.label ?? 'Seçilmedi',
                  onTap: () => context.push('/places'),
                ),
                const Divider(indent: 56),
                _Row(
                  icon: Icons.location_on_outlined,
                  title: 'Yaşadığım yer',
                  value: prefs.residence?.label ?? 'Seçilmedi',
                  onTap: () => context.push('/places'),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.lg),
          Card(
            child: Column(
              children: [
                _Row(icon: Icons.rate_review_outlined, title: 'Yorumlarım', onTap: () => openPrivate('/my-reviews')),
                const Divider(indent: 56),
                _Row(icon: Icons.favorite_outline_rounded, title: 'Favorilerim', onTap: () => context.go('/favorites')),
                const Divider(indent: 56),
                _Row(
                  icon: Icons.storefront_outlined,
                  title: 'İşletmelerim',
                  onTap: () => openPrivate('/my-businesses'),
                ),
                const Divider(indent: 56),
                _Row(
                  icon: Icons.add_business_outlined,
                  title: 'İşletme ekle',
                  onTap: () => openPrivate('/business-form'),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.lg),
          Card(
            child: Column(
              children: [
                _Row(icon: Icons.settings_outlined, title: 'Ayarlar', onTap: () => context.push('/settings')),
                if (user != null) ...[
                  const Divider(indent: 56),
                  _Row(
                    key: const Key('sign_out'),
                    icon: Icons.logout_rounded,
                    title: 'Çıkış yap',
                    onTap: () => signOutWithConfirm(context, ref),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GuestHeader extends StatelessWidget {
  const _GuestHeader();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Misafir olarak geziyorsun', style: context.text.headlineSmall),
      const SizedBox(height: Gap.xs),
      Text(
        'Yorum yazmak, favori eklemek ve işletmeni tanıtmak için giriş yap.',
        style: context.text.bodyMedium?.copyWith(color: context.colors.textSecondary),
      ),
      const SizedBox(height: Gap.lg),
      FilledButton(onPressed: () => context.push('/login'), child: const Text('Giriş yap veya kayıt ol')),
    ],
  );
}

class _UserHeader extends ConsumerWidget {
  const _UserHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    if (profile.hasError && !profile.isLoading) {
      return StateMessage.failure(profile.error!, compact: true, onRetry: () => ref.invalidate(profileProvider));
    }
    final p = profile.value;
    if (p == null) return const SkeletonBox(height: 72, radius: Radii.md);
    return Row(
      children: [
        UserAvatar(name: p.displayName, path: p.avatarPath, size: 68),
        const SizedBox(width: Gap.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.displayName, style: context.text.headlineSmall),
              Text(ref.watch(currentUserProvider)?.email ?? '', style: context.text.bodySmall),
            ],
          ),
        ),
        IconButton(
          onPressed: () => context.push('/edit-profile'),
          tooltip: 'Profili düzenle',
          icon: const Icon(Icons.edit_outlined),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({super.key, required this.icon, required this.title, required this.onTap, this.value});
  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: value == null ? null : Text(value!),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}
