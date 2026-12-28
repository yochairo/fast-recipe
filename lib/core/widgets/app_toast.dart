import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum AppToastType { success, error, warning, info }

abstract final class AppToast {
  static void show(
    BuildContext context,
    String message, {
    AppToastType type = AppToastType.info,
    Duration? duration,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    final resolvedDuration =
        duration ??
        switch (type) {
          AppToastType.error ||
          AppToastType.warning => const Duration(seconds: 4),
          AppToastType.success ||
          AppToastType.info => const Duration(seconds: 3),
        };

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          padding: EdgeInsets.zero,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          duration: resolvedDuration,
          content: _AppToastContent(
            message: message,
            type: type,
            onDismiss: messenger.hideCurrentSnackBar,
          ),
        ),
      );
  }

  static void success(
    BuildContext context,
    String message, {
    Duration? duration,
  }) => show(context, message, type: AppToastType.success, duration: duration);

  static void error(
    BuildContext context,
    String message, {
    Duration? duration,
  }) => show(context, message, type: AppToastType.error, duration: duration);

  static void warning(
    BuildContext context,
    String message, {
    Duration? duration,
  }) => show(context, message, type: AppToastType.warning, duration: duration);

  static void info(
    BuildContext context,
    String message, {
    Duration? duration,
  }) => show(context, message, type: AppToastType.info, duration: duration);
}

class _AppToastContent extends StatelessWidget {
  const _AppToastContent({
    required this.message,
    required this.type,
    required this.onDismiss,
  });

  final String message;
  final AppToastType type;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final (Color accentColor, IconData icon) = switch (type) {
      AppToastType.success => (colors.success, Icons.check_circle_rounded),
      AppToastType.error => (colors.error, Icons.error_rounded),
      AppToastType.warning => (colors.brandOrange, Icons.warning_amber_rounded),
      AppToastType.info => (colors.primary, Icons.info_rounded),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: accentColor.withValues(alpha: isDark ? 0.45 : 0.30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.40 : 0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accentColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.text,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: onDismiss,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                Icons.close_rounded,
                size: 18,
                color: colors.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
