import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/services/image_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/feedback.dart';
import '../../../shared/widgets/remote_image.dart';
import '../../business/domain/business.dart';
import '../../business/domain/opening_hours.dart';
import '../../reviews/presentation/review_widgets.dart';
import '../domain/managed_business.dart';
import 'management_providers.dart';

/// Başvuru formu ile yönetim panelinin ortak düzenleyicileri.

List<WorkingDay> defaultWorkingHours() => [
  for (var day = 1; day <= 7; day++)
    WorkingDay(dayOfWeek: day, openTime: '09:00', closeTime: '19:00', isClosed: day == 7),
];

class WorkingHoursEditor extends StatelessWidget {
  const WorkingHoursEditor({super.key, required this.hours, required this.onChanged});
  final List<WorkingDay> hours;
  final ValueChanged<List<WorkingDay>> onChanged;

  void _set(WorkingDay day) => onChanged([for (final h in hours) h.dayOfWeek == day.dayOfWeek ? day : h]);

  Future<void> _pick(BuildContext context, WorkingDay day, {required bool open}) async {
    final parts = ((open ? day.openTime : day.closeTime) ?? (open ? '09:00' : '19:00')).split(':');
    final picked = await showTimePicker(
      context: context,
      helpText: open ? 'Açılış saati' : 'Kapanış saati',
      initialTime: TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
      builder: (context, child) =>
          MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    if (picked == null || !context.mounted) return;
    final text = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    final changed = open ? day.copyWith(openTime: text) : day.copyWith(closeTime: text);
    if (changed.openTime == changed.closeTime) {
      return showMessage(context, 'Açılış ve kapanış aynı olamaz. Gün boyu açıksan "24 saat açık" seç.');
    }
    _set(changed);
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final day in hours) ...[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              SizedBox(width: 96, child: Text(dayNames[day.dayOfWeek - 1], style: context.text.titleSmall)),
              Expanded(
                child: day.isClosed || day.isOpen24Hours
                    ? Text(describeDay(day), style: context.text.bodyMedium)
                    : Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () => _pick(context, day, open: true),
                            child: Text(day.openTime ?? '--:--'),
                          ),
                          const Text('–'),
                          TextButton(
                            onPressed: () => _pick(context, day, open: false),
                            child: Text(day.closeTime ?? '--:--'),
                          ),
                        ],
                      ),
              ),
              PopupMenuButton<int>(
                tooltip: '${dayNames[day.dayOfWeek - 1]} seçenekleri',
                onSelected: (v) => switch (v) {
                  0 => _set(
                    day.copyWith(
                      isClosed: false,
                      isOpen24Hours: false,
                      openTime: day.openTime ?? '09:00',
                      closeTime: day.closeTime ?? '19:00',
                    ),
                  ),
                  1 => _set(day.copyWith(isClosed: true, isOpen24Hours: false)),
                  2 => _set(day.copyWith(isClosed: false, isOpen24Hours: true)),
                  _ => onChanged([for (final h in hours) day.copyWith(dayOfWeek: h.dayOfWeek)]),
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 0, child: Text('Saat belirle')),
                  PopupMenuItem(value: 1, child: Text('Kapalı')),
                  PopupMenuItem(value: 2, child: Text('24 saat açık')),
                  PopupMenuItem(value: 3, child: Text('Tüm günlere uygula')),
                ],
              ),
            ],
          ),
        ),
        const Divider(),
      ],
    ],
  );
}

/// Hizmet ekleme/silme anında sunucuya yazılır.
class ServicesEditor extends ConsumerWidget {
  const ServicesEditor({super.key, required this.business});
  final ManagedBusiness business;

  Future<void> _delete(BuildContext context, WidgetRef ref, ServiceItem s) async {
    try {
      await ref.read(businessManagementRepositoryProvider).deleteService(s.id);
      refreshManaged(ref, business.id!);
    } catch (e) {
      if (context.mounted) showFailure(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final s in business.services)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(s.name),
          subtitle: s.priceFrom == null ? null : Text(formatPriceRange(s.priceFrom, s.priceTo)!),
          trailing: IconButton(
            tooltip: '${s.name} hizmetini sil',
            onPressed: () => _delete(context, ref, s),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ),
      if (business.services.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Gap.md),
          child: Text('Henüz hizmet eklemedin.', style: context.text.bodySmall),
        ),
      const SizedBox(height: Gap.sm),
      OutlinedButton.icon(
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => _ServiceSheet(businessId: business.id!),
        ),
        icon: const Icon(Icons.add_rounded, size: 20),
        label: const Text('Hizmet ekle'),
      ),
    ],
  );
}

class _SheetForm extends StatelessWidget {
  const _SheetForm({required this.formKey, required this.title, required this.children});
  final GlobalKey<FormState> formKey;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.xl + MediaQuery.viewInsetsOf(context).bottom),
    child: Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Gap.md,
        children: [
          Text(title, style: context.text.headlineSmall),
          ...children,
        ],
      ),
    ),
  );
}

class _ServiceSheet extends ConsumerStatefulWidget {
  const _ServiceSheet({required this.businessId});
  final String businessId;

  @override
  ConsumerState<_ServiceSheet> createState() => _ServiceSheetState();
}

class _ServiceSheetState extends ConsumerState<_ServiceSheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(), _from = TextEditingController(), _to = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await ref
        .read(businessManagementRepositoryProvider)
        .addService(
          widget.businessId,
          _name.text,
          priceFrom: num.tryParse(_from.text),
          priceTo: num.tryParse(_to.text),
        );
    refreshManaged(ref, widget.businessId);
    if (mounted) Navigator.pop(context);
  }

  Widget _price(TextEditingController c, String label, [String? Function(String?)? validator]) => TextFormField(
    controller: c,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(7)],
    validator: validator,
    decoration: InputDecoration(labelText: label, suffixText: '₺'),
  );

  @override
  Widget build(BuildContext context) => _SheetForm(
    formKey: _form,
    title: 'Hizmet ekle',
    children: [
      TextFormField(
        controller: _name,
        maxLength: 80,
        autofocus: true,
        validator: (v) => Validators.required(v, label: 'Hizmet adı'),
        decoration: const InputDecoration(labelText: 'Hizmet adı', hintText: 'Örneğin: Fren balata değişimi'),
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _price(_from, 'En az fiyat')),
          const SizedBox(width: Gap.md),
          Expanded(
            child: _price(_to, 'En çok fiyat', (v) {
              final from = num.tryParse(_from.text), to = num.tryParse(v ?? '');
              if (to == null) return null;
              if (from == null) return 'Önce en az fiyatı yaz.';
              return to < from ? 'En az fiyattan büyük olmalı.' : null;
            }),
          ),
        ],
      ),
      Text('Fiyat yazmak zorunlu değildir.', style: context.text.bodySmall),
      AsyncButton(label: 'Ekle', onPressed: _save),
    ],
  );
}

/// Logo, kapak ve galeri. Yüklenen her görsel moderatör onayından sonra yayınlanır.
class ImagesEditor extends ConsumerWidget {
  const ImagesEditor({super.key, required this.business});
  final ManagedBusiness business;
  static const _maxGallery = 5;

  Future<void> _add(WidgetRef ref, BusinessImageKind kind) async {
    final image = await ref
        .read(imageServiceProvider)
        .pick(kind == BusinessImageKind.cover ? ImagePreset.cover : ImagePreset.gallery);
    if (image == null) return;
    await ref.read(businessManagementRepositoryProvider).addImage(business.id!, kind, image);
    refreshManaged(ref, business.id!);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, ManagedImage image) async {
    if (!await confirm(
      context,
      title: 'Fotoğrafı sil',
      message: 'Fotoğraf kalıcı olarak silinir.',
      action: 'Sil',
      destructive: true,
    )) {
      return;
    }
    try {
      await ref.read(businessManagementRepositoryProvider).deleteImage(image);
      refreshManaged(ref, business.id!);
    } catch (e) {
      if (context.mounted) showFailure(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    List<ManagedImage> of(BusinessImageKind kind) => business.images.where((i) => i.kind == kind).toList();
    Widget group(BusinessImageKind kind, String title, String hint, String add) {
      final images = of(kind);
      final canAdd = kind != BusinessImageKind.gallery || images.length < _maxGallery;
      return Padding(
        padding: const EdgeInsets.only(bottom: Gap.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: context.text.titleSmall),
            Text(hint, style: context.text.bodySmall),
            if (images.isNotEmpty) ...[
              const SizedBox(height: Gap.md),
              Wrap(
                spacing: Gap.sm,
                runSpacing: Gap.sm,
                children: [
                  for (final i in images)
                    Column(
                      children: [
                        PhotoThumb(
                          bucket: ImageBucket.businessImages,
                          path: i.thumbnailPath,
                          isPending: i.moderation == 'pending',
                        ),
                        if (i.moderation == 'rejected')
                          Text('Onaylanmadı', style: context.text.labelSmall?.copyWith(color: context.scheme.error)),
                        TextButton(onPressed: () => _delete(context, ref, i), child: const Text('Sil')),
                      ],
                    ),
                ],
              ),
            ],
            if (canAdd) ...[
              const SizedBox(height: Gap.sm),
              AsyncButton(
                label: add,
                icon: Icons.add_a_photo_outlined,
                outlined: true,
                onPressed: () => _add(ref, kind),
              ),
            ],
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        group(
          BusinessImageKind.cover,
          'Kapak fotoğrafı',
          'Dükkânını veya işini gösteren yatay bir fotoğraf.',
          'Kapak seç',
        ),
        group(BusinessImageKind.logo, 'Logo', 'İsteğe bağlı, kare olması iyi olur.', 'Logo seç'),
        group(BusinessImageKind.gallery, 'Galeri', 'En fazla $_maxGallery fotoğraf.', 'Fotoğraf ekle'),
        Text('Fotoğraflar onaylandıktan sonra yayınlanır.', style: context.text.bodySmall),
      ],
    );
  }
}

class CampaignsEditor extends ConsumerWidget {
  const CampaignsEditor({super.key, required this.business});
  final ManagedBusiness business;

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(BusinessManagementRepository r) f,
  ) async {
    try {
      await f(ref.read(businessManagementRepositoryProvider));
      refreshManaged(ref, business.id!);
    } catch (e) {
      if (context.mounted) showFailure(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final c in business.campaigns)
          Card(
            margin: const EdgeInsets.only(bottom: Gap.md),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.lg, Gap.sm, Gap.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.title, style: context.text.titleSmall),
                  if (c.description != null) Text(c.description!, style: context.text.bodyMedium),
                  Text(
                    '${c.isRunning(now)
                        ? 'Yayında'
                        : c.endsAt.isBefore(now)
                        ? 'Süresi doldu'
                        : c.status == CampaignStatus.paused
                        ? 'Duraklatıldı'
                        : 'Bekliyor'} · Son gün ${formatDate(c.endsAt)}',
                    style: context.text.bodySmall,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (c.endsAt.isAfter(now))
                        TextButton(
                          onPressed: () => _run(
                            context,
                            ref,
                            (r) => r.setCampaignStatus(
                              c.id,
                              c.status == CampaignStatus.active ? CampaignStatus.paused : CampaignStatus.active,
                            ),
                          ),
                          child: Text(c.status == CampaignStatus.active ? 'Duraklat' : 'Yayınla'),
                        ),
                      TextButton(
                        onPressed: () => _run(context, ref, (r) => r.deleteCampaign(c.id)),
                        style: TextButton.styleFrom(foregroundColor: context.scheme.error),
                        child: const Text('Sil'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        if (business.campaigns.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Gap.md),
            child: Text('Henüz kampanyan yok.', style: context.text.bodySmall),
          ),
        OutlinedButton.icon(
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            builder: (_) => _CampaignSheet(businessId: business.id!),
          ),
          icon: const Icon(Icons.add_rounded, size: 20),
          label: const Text('Kampanya ekle'),
        ),
      ],
    );
  }
}

class _CampaignSheet extends ConsumerStatefulWidget {
  const _CampaignSheet({required this.businessId});
  final String businessId;

  @override
  ConsumerState<_CampaignSheet> createState() => _CampaignSheetState();
}

class _CampaignSheetState extends ConsumerState<_CampaignSheet> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController(), _description = TextEditingController(), _discount = TextEditingController();
  DateTime _endsAt = DateTime.now().add(const Duration(days: 14));

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _discount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _endsAt,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      helpText: 'Kampanyanın son günü',
    );
    if (picked != null) setState(() => _endsAt = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await ref
        .read(businessManagementRepositoryProvider)
        .addCampaign(
          widget.businessId,
          title: _title.text,
          description: _description.text,
          discount: num.tryParse(_discount.text),
          // Seçilen gün dahildir.
          endsAt: DateTime(_endsAt.year, _endsAt.month, _endsAt.day, 23, 59, 59),
        );
    refreshManaged(ref, widget.businessId);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => _SheetForm(
    formKey: _form,
    title: 'Kampanya ekle',
    children: [
      TextFormField(
        controller: _title,
        maxLength: 80,
        validator: (v) => Validators.required(v, min: 3, label: 'Başlık'),
        decoration: const InputDecoration(labelText: 'Başlık', hintText: 'Örneğin: Hemşehrilere %10 indirim'),
      ),
      TextFormField(
        controller: _description,
        maxLength: 500,
        maxLines: 3,
        decoration: const InputDecoration(labelText: 'Açıklama (isteğe bağlı)', alignLabelWithHint: true),
      ),
      TextFormField(
        controller: _discount,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (v) => (int.tryParse(v ?? '') ?? 0) > 100 ? 'En fazla 100 olabilir.' : null,
        decoration: const InputDecoration(labelText: 'İndirim oranı (isteğe bağlı)', suffixText: '%'),
      ),
      OutlinedButton.icon(
        onPressed: _pickDate,
        icon: const Icon(Icons.event_rounded, size: 20),
        label: Text('Son gün: ${formatDate(_endsAt)}'),
      ),
      AsyncButton(label: 'Yayınla', onPressed: _save),
    ],
  );
}
