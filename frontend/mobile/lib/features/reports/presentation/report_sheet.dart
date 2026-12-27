import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../shared/widgets/feedback.dart';
import '../../auth/presentation/login_page.dart';
import '../domain/report.dart';

/// [reasons] tek elemanlıysa neden sorulmaz (ör. "yanlış bilgi bildir").
Future<void> showReportSheet(
  BuildContext context,
  WidgetRef ref, {
  required ReportTarget target,
  required String title,
  required List<ReportReason> reasons,
}) async {
  if (!await ensureSignedIn(context, ref) || !context.mounted) return;
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ReportSheet(target: target, title: title, reasons: reasons),
  );
  if (sent == true && context.mounted) showMessage(context, 'Bildirimin alındı. Ekibimiz inceleyecek.');
}

class _ReportSheet extends ConsumerStatefulWidget {
  const _ReportSheet({required this.target, required this.title, required this.reasons});
  final ReportTarget target;
  final String title;
  final List<ReportReason> reasons;

  @override
  ConsumerState<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<_ReportSheet> {
  late ReportReason _reason = widget.reasons.first;
  final _description = TextEditingController();

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.xl + MediaQuery.viewInsetsOf(context).bottom),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.title, style: context.text.headlineSmall),
        const SizedBox(height: Gap.sm),
        RadioGroup<ReportReason>(
          groupValue: _reason,
          onChanged: (v) => setState(() => _reason = v ?? _reason),
          child: Column(
            children: [
              for (final r in widget.reasons)
                RadioListTile(value: r, title: Text(r.label), contentPadding: EdgeInsets.zero),
            ],
          ),
        ),
        const SizedBox(height: Gap.sm),
        TextField(
          controller: _description,
          maxLines: 3,
          maxLength: 500,
          decoration: const InputDecoration(labelText: 'Açıklama (isteğe bağlı)', alignLabelWithHint: true),
        ),
        const SizedBox(height: Gap.sm),
        AsyncButton(
          label: 'Bildir',
          onPressed: () async {
            await ref.read(reportRepositoryProvider).submit(widget.target, _reason, _description.text);
            if (context.mounted) Navigator.pop(context, true);
          },
        ),
      ],
    ),
  );
}
