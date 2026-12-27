import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers.dart';
import '../../../../app/theme/tokens.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/geo.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../../../shared/widgets/place_picker.dart';
import '../../../business/domain/opening_hours.dart';
import '../../../map/presentation/business_map.dart';
import '../../../map/presentation/location_picker_page.dart';
import '../../../reference/domain/reference.dart';
import '../../../reference/reference_providers.dart';
import '../../../settings/preferences.dart';
import '../../domain/managed_business.dart';
import '../editors.dart';
import '../management_providers.dart';

/// 8 adımlı işletme formu. İlk adımdan sonra kayıt sunucuda taslak olarak durur;
/// uygulama kapansa bile "İşletmelerim" ekranından devam edilir.
class BusinessFormPage extends ConsumerStatefulWidget {
  const BusinessFormPage({super.key, this.businessId});
  final String? businessId;

  @override
  ConsumerState<BusinessFormPage> createState() => _BusinessFormPageState();
}

const _steps = [
  'Temel bilgiler',
  'Memleket',
  'Adres ve konum',
  'İletişim',
  'Fotoğraflar',
  'Çalışma saatleri',
  'Hizmetler',
  'Önizleme',
];

class _BusinessFormPageState extends ConsumerState<BusinessFormPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(), _description = TextEditingController();
  final _neighborhood = TextEditingController(), _address = TextEditingController();
  final _phone = TextEditingController(), _whatsapp = TextEditingController();
  final _website = TextEditingController(), _instagram = TextEditingController();

  ManagedBusiness _b = const ManagedBusiness();
  PlaceChoice? _hometown, _place;
  int _step = 0;
  bool _loading = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    if (widget.businessId == null) {
      final prefs = ref.read(preferencesProvider);
      _hometown = prefs.hometown;
      _place = prefs.residence;
      _b = _b.copyWith(workingHours: defaultWorkingHours());
    } else {
      _load();
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _description, _neighborhood, _address, _phone, _whatsapp, _website, _instagram]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<PlaceChoice?> _choice(int? cityId, int? districtId) async {
    if (cityId == null) return null;
    final city = (await ref.read(citiesProvider.future)).firstWhere((c) => c.id == cityId);
    final district = districtId == null
        ? null
        : (await ref.read(districtsProvider(cityId).future)).where((d) => d.id == districtId).firstOrNull;
    return PlaceChoice(cityId: cityId, cityName: city.name, districtId: district?.id, districtName: district?.name);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final b = await ref.read(businessManagementRepositoryProvider).load(widget.businessId!);
      final hometown = await _choice(b.hometownCityId, b.hometownDistrictId);
      final place = await _choice(b.cityId, b.districtId);
      if (!mounted) return;
      _name.text = b.name;
      _description.text = b.description ?? '';
      _neighborhood.text = b.neighborhood ?? '';
      _address.text = b.address ?? '';
      _phone.text = b.phone ?? '';
      _whatsapp.text = b.whatsapp ?? '';
      _website.text = b.website ?? '';
      _instagram.text = b.instagram ?? '';
      setState(() {
        _hometown = hometown;
        _place = place;
        _b = b.workingHours.isEmpty ? b.copyWith(workingHours: defaultWorkingHours()) : b;
        _loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e;
        });
      }
    }
  }

  ManagedBusiness _collect() => _b.copyWith(
    name: _name.text,
    description: _description.text,
    hometownCityId: _hometown?.cityId,
    hometownDistrictId: _hometown?.districtId,
    cityId: _place?.cityId,
    districtId: _place?.districtId,
    neighborhood: _neighborhood.text,
    address: _address.text,
    phone: normalizePhone(_phone.text),
    whatsapp: normalizePhone(_whatsapp.text),
    website: _website.text.trim().isEmpty ? null : normalizeWebsite(_website.text),
    instagram: _instagram.text.trim().replaceFirst('@', ''),
  );

  /// Bulunulan adımı doğrular ve sunucuya taslak olarak yazar.
  Future<void> _save() async {
    if (_step == 0 && _b.categoryId == null) throw const ValidationFailure('Bir kategori seç.');
    if (_step == 2 && _place != null && _place!.districtId == null) throw const ValidationFailure('İlçeyi seç.');
    final repo = ref.read(businessManagementRepositoryProvider);
    if (_step <= 3) {
      final hours = _b.workingHours;
      final saved = await repo.saveDetails(_collect());
      if (!mounted) return;
      setState(() => _b = saved.workingHours.isEmpty ? saved.copyWith(workingHours: hours) : saved);
    } else if (_step == 5) {
      await repo.saveWorkingHours(_b.id!, _b.workingHours);
    }
    refreshManaged(ref, _b.id!);
  }

  Future<void> _next() async {
    if (!_form.currentState!.validate()) return;
    await _save();
    if (mounted) setState(() => _step++);
  }

  Future<void> _saveAndExit() async {
    if (!_form.currentState!.validate()) return;
    await _save();
    if (!mounted) return;
    showMessage(context, _b.status == BusinessStatus.draft ? 'Taslağın kaydedildi.' : 'Değişiklikler kaydedildi.');
    context.pop();
  }

  Future<void> _submit() async {
    await ref.read(businessManagementRepositoryProvider).submit(_b.id!);
    refreshManaged(ref, _b.id!);
    if (!mounted) return;
    showMessage(context, 'Başvurun alındı. İncelendikten sonra yayınlanacak.');
    context.pushReplacement('/manage/${_b.id}');
  }

  Future<void> _pickLocation() async {
    final city = (await ref.read(citiesProvider.future)).where((c) => c.id == _place?.cityId).firstOrNull;
    if (!mounted) return;
    // Açık bir uyarı sonraki sayfanın alt düğmesini örtmesin.
    ScaffoldMessenger.of(context).clearSnackBars();
    final point = await Navigator.of(context).push<GeoPoint>(
      MaterialPageRoute(
        builder: (_) => LocationPickerPage(
          initial: _b.location ?? (city == null ? defaultCenter : GeoPoint(city.latitude, city.longitude)),
          zoom: _b.location != null
              ? 16
              : city == null
              ? 5
              : 11,
        ),
      ),
    );
    if (point != null) setState(() => _b = _b.copyWith(location: point));
  }

  Future<void> _pickCategory(List<Category> categories) async {
    // Alt kategoriler üst adıyla yazılır ki "Kaporta" tek başına kalmasın.
    String label(Category c) {
      final parent = categories.where((p) => p.id == c.parentId).firstOrNull;
      return parent == null ? c.name : '${parent.name} › ${c.name}';
    }

    final picked = await showSearchPicker(
      context,
      title: 'Kategori seç',
      searchHint: 'Kategori ara',
      watch: (_) => AsyncData([for (final (i, c) in categories.indexed) PickerItem(i, label(c))]),
    );
    if (picked != null) setState(() => _b = _b.copyWith(categoryId: categories[picked.id].id));
  }

  @override
  Widget build(BuildContext context) {
    final id = _b.id;
    // Fotoğraf ve hizmet düzenleyicileri sunucuya yazar; güncel liste buradan gelir.
    final live = id == null ? null : ref.watch(managedBusinessProvider(id)).value;
    if (_loading || _error != null) {
      return Scaffold(
        appBar: AppBar(),
        body: _error == null
            ? const Center(child: CircularProgressIndicator())
            : StateMessage.failure(_error!, onRetry: _load),
      );
    }
    final last = _step == _steps.length - 1;
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_steps[_step]),
          actions: [
            if (id != null && !last)
              TextButton(
                onPressed: () async {
                  try {
                    await _saveAndExit();
                  } catch (e) {
                    if (context.mounted) showFailure(context, e);
                  }
                },
                child: const Text('Kaydet ve çık'),
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Gap.page),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(value: (_step + 1) / _steps.length, minHeight: 6),
                    ),
                    const SizedBox(height: 6),
                    Text('${_step + 1} / ${_steps.length}', style: context.text.bodySmall),
                  ],
                ),
              ),
              Expanded(
                child: Form(
                  key: _form,
                  child: ListView(
                    key: ValueKey(_step),
                    padding: const EdgeInsets.fromLTRB(Gap.page, Gap.md, Gap.page, Gap.xl),
                    children: [_body(context, live ?? _b)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, Gap.lg),
                child: SizedBox(
                  width: double.infinity,
                  child: !last
                      ? AsyncButton(key: const Key('form_next'), label: 'Devam et', onPressed: _next)
                      : _b.status.canSubmit
                      ? AsyncButton(
                          key: const Key('form_submit'),
                          label: 'Başvuruyu gönder',
                          onPressed: (live ?? _b).missingFields.isEmpty ? _submit : null,
                        )
                      : FilledButton(onPressed: () => context.pop(), child: const Text('Tamam')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _column(List<Widget> children) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Gap.md, children: children);

  Widget _field(
    TextEditingController controller,
    String label, {
    String? hint,
    int? maxLength,
    int maxLines = 1,
    TextInputType? keyboard,
    String? Function(String?)? validator,
    Key? key,
  }) => TextFormField(
    key: key,
    controller: controller,
    maxLength: maxLength,
    maxLines: maxLines,
    keyboardType: keyboard,
    validator: validator,
    decoration: InputDecoration(labelText: label, hintText: hint, alignLabelWithHint: maxLines > 1),
  );

  Widget _body(BuildContext context, ManagedBusiness live) => switch (_step) {
    0 => _basics(context),
    1 => _column([
      Text(
        'Hemşehrilerin seni memleketinle arayacak. İstersen boş bırakabilirsin.',
        style: context.text.bodyMedium?.copyWith(color: context.colors.textSecondary),
      ),
      PlaceField(keyPrefix: 'form_hometown', value: _hometown, onChanged: (v) => setState(() => _hometown = v)),
    ]),
    2 => _column([
      PlaceField(
        keyPrefix: 'form_place',
        value: _place,
        districtLabel: 'İlçe seç',
        onChanged: (v) => setState(() {
          // Şehir değişince eski konum yanlış yerde kalmasın.
          if (v?.cityId != _place?.cityId) _b = _b.copyWith(location: null);
          _place = v;
        }),
      ),
      _field(_neighborhood, 'Mahalle (isteğe bağlı)', maxLength: 80),
      _field(_address, 'Açık adres', hint: 'Cadde, sokak, kapı numarası', maxLength: 300, maxLines: 3),
      SelectField(
        key: const Key('form_location'),
        icon: Icons.location_on_outlined,
        label: 'Haritada konum seç',
        value: _b.location == null ? null : 'Konum seçildi, değiştirmek için dokun',
        onTap: _pickLocation,
      ),
    ]),
    3 => _column([
      _field(
        _phone,
        'Telefon',
        hint: '05xx xxx xx xx',
        keyboard: TextInputType.phone,
        validator: Validators.optionalPhone,
        key: const Key('form_phone'),
      ),
      _field(_whatsapp, 'WhatsApp (isteğe bağlı)', keyboard: TextInputType.phone, validator: Validators.optionalPhone),
      _field(
        _website,
        'İnternet sitesi (isteğe bağlı)',
        keyboard: TextInputType.url,
        validator: Validators.optionalWebsite,
      ),
      _field(_instagram, 'Instagram (isteğe bağlı)', hint: 'kullaniciadi', validator: Validators.optionalInstagram),
      Text('Bu bilgiler işletme sayfanda herkese görünür.', style: context.text.bodySmall),
    ]),
    4 => ImagesEditor(business: live),
    5 => WorkingHoursEditor(
      hours: _b.workingHours,
      onChanged: (h) => setState(() => _b = _b.copyWith(workingHours: h)),
    ),
    6 => ServicesEditor(business: live),
    _ => _preview(context, live),
  };

  Widget _basics(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    return _column([
      if (_b.status == BusinessStatus.approved)
        Text(
          'Ad, kategori, adres, konum veya telefonu değiştirirsen işletmen yeniden incelemeye alınır.',
          style: context.text.bodySmall?.copyWith(color: context.colors.warning),
        ),
      _field(
        _name,
        'İşletme adı',
        maxLength: 80,
        validator: (v) => Validators.required(v, label: 'İşletme adı'),
        key: const Key('form_name'),
      ),
      SelectField(
        key: const Key('form_category'),
        icon: Icons.category_outlined,
        label: 'Kategori seç',
        value: categories.value?.where((c) => c.id == _b.categoryId).firstOrNull?.name,
        onTap: () => categories.hasValue ? _pickCategory(categories.requireValue) : ref.invalidate(categoriesProvider),
      ),
      _field(_description, 'Tanıtım yazısı', hint: 'Ne iş yaptığını kısaca anlat.', maxLength: 1500, maxLines: 6),
    ]);
  }

  Widget _preview(BuildContext context, ManagedBusiness b) {
    final category = ref.watch(categoriesProvider).value?.where((c) => c.id == b.categoryId).firstOrNull;
    Widget row(String label, String? value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.text.bodySmall),
          Text((value ?? '').isEmpty ? 'Belirtilmedi' : value!, style: context.text.bodyLarge),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (b.missingFields.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: Gap.md),
            padding: const EdgeInsets.all(Gap.md),
            decoration: BoxDecoration(
              color: context.colors.warningSurface,
              borderRadius: BorderRadius.circular(Radii.sm),
            ),
            child: Text(
              'Başvuru için eksik: ${b.missingFields.join(', ')}.',
              style: context.text.bodyMedium?.copyWith(color: context.colors.warning),
            ),
          ),
        Text(b.name, style: context.text.headlineMedium),
        row('Kategori', category?.name),
        row('Memleket', _hometown == null ? null : hometownAdjective(_hometown!.cityName)),
        row('Tanıtım', b.description),
        row('Adres', [b.neighborhood, b.address, _place?.label].nonNulls.join(', ')),
        row('Telefon', b.phone),
        row(
          'Çalışma saatleri',
          _b.workingHours.map((h) => '${dayNames[h.dayOfWeek - 1]}: ${describeDay(h)}').join('\n'),
        ),
        row('Hizmetler', b.services.map((s) => s.name).join(', ')),
        row('Fotoğraf', b.images.isEmpty ? null : '${b.images.length} fotoğraf'),
        const SizedBox(height: Gap.md),
        Text('Göndererek bu işletme adına bilgi vermeye yetkili olduğunu onaylarsın.', style: context.text.bodySmall),
      ],
    );
  }
}
