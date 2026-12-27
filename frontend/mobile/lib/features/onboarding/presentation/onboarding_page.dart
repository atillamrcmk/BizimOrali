import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../shared/design_system/hometown_art.dart';
import '../../../shared/widgets/brand.dart';
import '../../settings/preferences.dart';

const _pages = [
  (title: 'Memleketinden birilerini keşfet', body: 'Yaşadığın şehirde hemşehrilerinin işletmelerine ulaş.'),
  (title: 'Aradığın hizmet hemen yakınında', body: 'İşletmeleri haritada gör, yorumları incele ve iletişime geç.'),
  (title: 'Yerel işletmelere destek ol', body: 'Deneyimlerini paylaş ve güvendiğin işletmeleri öner.'),
];

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int page) =>
      _controller.animateToPage(page, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);

  Future<void> _finish() async {
    await ref.read(preferencesProvider.notifier).completeOnboarding();
    if (mounted) context.go('/places');
  }

  @override
  Widget build(BuildContext context) {
    final last = _index == _pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.sm, 0),
              child: Row(
                children: [
                  const Expanded(
                    child: Align(alignment: Alignment.centerLeft, child: BrandLogo(size: 24)),
                  ),
                  TextButton(onPressed: _finish, child: const Text('Atla')),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    padding: const EdgeInsets.all(Gap.page),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(Radii.lg),
                          child: Container(
                            height: (box.maxHeight * 0.52).clamp(180, 420),
                            width: double.infinity,
                            color: context.colors.primaryLight,
                            child: _Illustration(index: i),
                          ),
                        ),
                        const SizedBox(height: Gap.xxl),
                        Text(_pages[i].title, textAlign: TextAlign.center, style: context.text.headlineMedium),
                        const SizedBox(height: Gap.md),
                        Text(
                          _pages[i].body,
                          textAlign: TextAlign.center,
                          style: context.text.bodyLarge?.copyWith(color: context.colors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Semantics(
              label: 'Sayfa ${_index + 1} / ${_pages.length}',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _index ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _index ? context.scheme.primary : context.scheme.outline,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Gap.page),
              child: Row(
                children: [
                  if (_index > 0) ...[
                    OutlinedButton(onPressed: () => _go(_index - 1), child: const Text('Geri')),
                    const SizedBox(width: Gap.md),
                  ],
                  Expanded(
                    child: FilledButton(
                      key: const Key('onboarding_next'),
                      onPressed: last ? _finish : () => _go(_index + 1),
                      child: Text(last ? 'Başlayalım' : 'İleri'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      HometownArt(cityId: index == 0 ? 69 : null),
      if (index == 1) ...const [
        Align(
          alignment: Alignment(-0.6, -0.35),
          child: _Pin(icon: Icons.car_repair_rounded),
        ),
        Align(
          alignment: Alignment(0.05, -0.7),
          child: _Pin(icon: Icons.restaurant_rounded, highlighted: true),
        ),
        Align(
          alignment: Alignment(0.66, -0.12),
          child: _Pin(icon: Icons.content_cut_rounded),
        ),
      ],
      if (index == 2)
        Align(
          alignment: const Alignment(0, -0.45),
          child: Material(
            elevation: 3,
            shadowColor: Colors.black26,
            color: context.scheme.surface,
            borderRadius: BorderRadius.circular(Radii.md),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: Gap.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [for (var i = 0; i < 5; i++) Icon(Icons.star_rounded, size: 30, color: context.colors.star)],
              ),
            ),
          ),
        ),
    ],
  );
}

class _Pin extends StatelessWidget {
  const _Pin({required this.icon, this.highlighted = false});
  final IconData icon;
  final bool highlighted;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(Gap.md),
    decoration: BoxDecoration(
      color: highlighted ? context.colors.star : context.scheme.surface,
      shape: BoxShape.circle,
      boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 10, offset: Offset(0, 4))],
    ),
    child: Icon(icon, size: 28, color: highlighted ? Colors.white : context.scheme.primary),
  );
}
