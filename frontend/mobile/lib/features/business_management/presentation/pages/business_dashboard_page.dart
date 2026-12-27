import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers.dart';
import '../../../../app/theme/tokens.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../../business/domain/business.dart';
import '../../domain/managed_business.dart';
import '../editors.dart';
import '../management_providers.dart';
import 'my_businesses_page.dart';

class BusinessDashboardPage extends ConsumerWidget {
  const BusinessDashboardPage({super.key, required this.businessId});
  final String businessId;

  void _openEditor(BuildContext context, String title, Widget Function(ManagedBusiness b) editor) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => _EditorPage(businessId: businessId, title: title, editor: editor),
        ),
      );

  Future<void> _archive(BuildContext context, WidgetRef ref) async {
    if (!await confirm(
      context,
      title: 'İşletmeyi kaldır',
      message: 'İşletmen aramada ve haritada görünmez olur. Yeniden yayınlamak için destek ekibine yazman gerekir.',
      action: 'Kaldır',
      destructive: true,
    )) {
      return;
    }
    try {
      await ref.read(businessManagementRepositoryProvider).archive(businessId);
      ref.invalidate(myBusinessesProvider);
      if (context.mounted) context.pop();
    } catch (e) {
      if (context.mounted) showFailure(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final business = ref.watch(managedBusinessProvider(businessId));
    final b = business.value;
    if (b == null) {
      return Scaffold(
        appBar: AppBar(),
        body: business.hasError && !business.isLoading
            ? StateMessage.failure(business.error!, onRetry: () => ref.invalidate(managedBusinessProvider(businessId)))
            : const Center(child: CircularProgressIndicator()),
      );
    }
    Widget row(IconData icon, String title, String? subtitle, VoidCallback onTap) => ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
    final isLive = b.status == BusinessStatus.approved;
    return Scaffold(
      appBar: AppBar(title: Text(b.name)),
      body: RefreshIndicator(
        onRefresh: () async {
          refreshManaged(ref, businessId);
          ref.invalidate(businessStatisticsProvider(businessId));
          await ref.read(managedBusinessProvider(businessId).future);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, Gap.xxl),
          children: [
            _StatusCard(business: b),
            if (isLive) ...[const SizedBox(height: Gap.lg), _Statistics(businessId: businessId)],
            const SizedBox(height: Gap.lg),
            Card(
              child: Column(
                children: [
                  row(
                    Icons.edit_outlined,
                    'Bilgileri düzenle',
                    b.missingFields.isEmpty ? null : 'Eksik: ${b.missingFields.join(', ')}',
                    () => context.push('/business-form?id=$businessId'),
                  ),
                  const Divider(indent: 56),
                  row(
                    Icons.photo_library_outlined,
                    'Fotoğraflar',
                    '${b.images.length} fotoğraf',
                    () => _openEditor(context, 'Fotoğraflar', (b) => ImagesEditor(business: b)),
                  ),
                  const Divider(indent: 56),
                  row(
                    Icons.handyman_outlined,
                    'Hizmetler ve fiyatlar',
                    '${b.services.length} hizmet',
                    () => _openEditor(context, 'Hizmetler', (b) => ServicesEditor(business: b)),
                  ),
                  const Divider(indent: 56),
                  row(
                    Icons.schedule_rounded,
                    'Çalışma saatleri',
                    b.workingHours.isEmpty ? 'Belirtilmedi' : null,
                    () => _openEditor(context, 'Çalışma saatleri', (b) => _HoursForm(business: b)),
                  ),
                  const Divider(indent: 56),
                  row(
                    Icons.local_offer_outlined,
                    'Kampanyalar',
                    '${b.campaigns.length} kampanya',
                    () => _openEditor(context, 'Kampanyalar', (b) => CampaignsEditor(business: b)),
                  ),
                ],
              ),
            ),
            if (isLive) ...[
              const SizedBox(height: Gap.lg),
              Card(
                child: Column(
                  children: [
                    row(
                      Icons.rate_review_outlined,
                      'Gelen yorumlar',
                      'Yorumları oku ve yanıtla',
                      () => context.push('/business/$businessId/reviews'),
                    ),
                    const Divider(indent: 56),
                    row(
                      Icons.visibility_outlined,
                      'Müşterinin gördüğü sayfa',
                      null,
                      () => context.push('/business/$businessId'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: Gap.lg),
            TextButton(
              onPressed: () => _archive(context, ref),
              style: TextButton.styleFrom(foregroundColor: context.scheme.error),
              child: const Text('İşletmeyi kaldır'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends ConsumerWidget {
  const _StatusCard({required this.business});
  final ManagedBusiness business;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = business;
    final repo = ref.read(businessManagementRepositoryProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Gap.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text('Yayın durumu', style: context.text.titleSmall)),
                StatusLabel(status: b.status),
              ],
            ),
            const SizedBox(height: Gap.sm),
            Text(switch (b.status) {
              BusinessStatus.draft => 'Bilgilerini tamamlayıp başvurunu gönder.',
              BusinessStatus.pendingReview => 'Başvurun inceleniyor. Sonuçlanınca durumu burada göreceksin.',
              BusinessStatus.approved => 'İşletmen aramada ve haritada görünüyor.',
              BusinessStatus.rejected => 'Notu dikkate alıp bilgilerini düzelttikten sonra yeniden gönderebilirsin.',
              BusinessStatus.suspended => 'İşletmen geçici olarak yayından kaldırıldı.',
              BusinessStatus.archived => 'İşletmen yayında değil.',
            }, style: context.text.bodyMedium),
            if ((b.moderationNote ?? '').isNotEmpty) ...[
              const SizedBox(height: Gap.sm),
              Text('Not: ${b.moderationNote}', style: context.text.bodyMedium?.copyWith(color: context.scheme.error)),
            ],
            if (b.status.canSubmit && b.missingFields.isEmpty) ...[
              const SizedBox(height: Gap.md),
              AsyncButton(
                label: 'Başvuruyu gönder',
                onPressed: () async {
                  await repo.submit(b.id!);
                  refreshManaged(ref, b.id!);
                },
              ),
            ],
            const Padding(
              padding: EdgeInsets.symmetric(vertical: Gap.md),
              child: Divider(),
            ),
            Row(
              children: [
                Expanded(child: Text('Doğrulama', style: context.text.titleSmall)),
                Text(b.verification.label, style: context.text.labelLarge),
              ],
            ),
            if (b.status == BusinessStatus.approved &&
                (b.verification == VerificationStatus.unverified || b.verification == VerificationStatus.rejected)) ...[
              const SizedBox(height: Gap.xs),
              Text(
                'Doğrulanan işletmeler rozet alır. Ekibimiz işletmenin gerçek olduğunu seninle iletişime geçerek kontrol eder.',
                style: context.text.bodySmall,
              ),
              const SizedBox(height: Gap.md),
              AsyncButton(
                label: 'Doğrulama iste',
                outlined: true,
                onPressed: () async {
                  await repo.requestVerification(b.id!);
                  refreshManaged(ref, b.id!);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Statistics extends ConsumerWidget {
  const _Statistics({required this.businessId});
  final String businessId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(businessStatisticsProvider(businessId)).value;
    Widget cell(String label, int? value) => Expanded(
      child: Column(
        children: [
          Text(value == null ? '–' : '$value', style: context.text.headlineSmall),
          Text(label, textAlign: TextAlign.center, style: context.text.bodySmall),
        ],
      ),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Gap.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Son 30 gün', style: context.text.titleSmall),
            const SizedBox(height: Gap.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                cell('Ziyaret', s?.events[BusinessEvent.profileView]),
                cell('Arama', s?.events[BusinessEvent.phoneTap]),
                cell('WhatsApp', s?.events[BusinessEvent.whatsappTap]),
                cell('Yol tarifi', s?.events[BusinessEvent.directionsTap]),
              ],
            ),
            const SizedBox(height: Gap.md),
            Text('Toplam ${s?.favorites ?? '–'} kişi favorisine ekledi.', style: context.text.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _EditorPage extends ConsumerWidget {
  const _EditorPage({required this.businessId, required this.title, required this.editor});
  final String businessId;
  final String title;
  final Widget Function(ManagedBusiness b) editor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = ref.watch(managedBusinessProvider(businessId)).value;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: b == null
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(padding: const EdgeInsets.all(Gap.page), children: [editor(b)]),
            ),
    );
  }
}

class _HoursForm extends ConsumerStatefulWidget {
  const _HoursForm({required this.business});
  final ManagedBusiness business;

  @override
  ConsumerState<_HoursForm> createState() => _HoursFormState();
}

class _HoursFormState extends ConsumerState<_HoursForm> {
  late var _hours = widget.business.workingHours.isEmpty ? defaultWorkingHours() : widget.business.workingHours;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      WorkingHoursEditor(hours: _hours, onChanged: (h) => setState(() => _hours = h)),
      const SizedBox(height: Gap.xl),
      AsyncButton(
        label: 'Kaydet',
        onPressed: () async {
          await ref.read(businessManagementRepositoryProvider).saveWorkingHours(widget.business.id!, _hours);
          refreshManaged(ref, widget.business.id!);
          if (context.mounted) Navigator.pop(context);
        },
      ),
    ],
  );
}
