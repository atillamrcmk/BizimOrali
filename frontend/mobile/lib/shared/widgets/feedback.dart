import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';
import '../../core/errors/failure.dart';

void showMessage(BuildContext context, String message) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(message)));

void showFailure(BuildContext context, Object error) => showMessage(context, failureMessage(error));

/// Boş, çevrimdışı ve hata durumları için ortak görünüm.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  /// Hatayı türüne göre çevrimdışı veya genel hata olarak gösterir.
  factory StateMessage.failure(Object error, {VoidCallback? onRetry, bool compact = false}) => StateMessage(
    icon: error is NetworkFailure ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
    title: error is NetworkFailure ? 'Bağlantı yok' : 'Bir sorun oluştu',
    message: failureMessage(error),
    actionLabel: onRetry == null ? null : 'Tekrar dene',
    onAction: onRetry,
    compact: compact,
  );

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: Gap.xxl, vertical: compact ? Gap.lg : Gap.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 32 : 48, color: context.colors.textSecondary),
          const SizedBox(height: Gap.md),
          Text(title, style: context.text.titleMedium, textAlign: TextAlign.center),
          if (message != null) ...[
            const SizedBox(height: Gap.xs),
            Text(message!, style: context.text.bodySmall, textAlign: TextAlign.center),
          ],
          if (onAction != null) ...[
            const SizedBox(height: Gap.lg),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel ?? 'Tekrar dene')),
          ],
        ],
      ),
    ),
  );
}

/// İşlem sürerken kendini kilitleyen ana düğme; çift gönderimi önler.
class AsyncButton extends StatefulWidget {
  const AsyncButton({super.key, required this.label, required this.onPressed, this.icon, this.outlined = false});
  final String label;
  final Future<void> Function()? onPressed;
  final IconData? icon;
  final bool outlined;

  @override
  State<AsyncButton> createState() => _AsyncButtonState();
}

class _AsyncButtonState extends State<AsyncButton> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    try {
      await widget.onPressed!();
    } catch (e) {
      if (mounted) showFailure(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final onPressed = _busy || widget.onPressed == null ? null : _run;
    final child = _busy
        ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.4))
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[Icon(widget.icon, size: 20), const SizedBox(width: Gap.sm)],
              Flexible(child: Text(widget.label, textAlign: TextAlign.center)),
            ],
          );
    return widget.outlined
        ? OutlinedButton(onPressed: onPressed, child: child)
        : FilledButton(onPressed: onPressed, child: child);
  }
}

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, this.height = 16, this.radius = Radii.sm});
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: context.scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  bool destructive = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Vazgeç')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: destructive ? TextButton.styleFrom(foregroundColor: context.scheme.error) : null,
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
