import 'package:flutter/material.dart';
import 'package:manga_app/domain/services/storage_eviction_service.dart';
import 'package:manga_app/theme/app_theme.dart';

class StorageQuotaCard extends StatelessWidget {
  const StorageQuotaCard({
    super.key,
    required this.usedBytes,
    required this.limitGb,
    required this.wifiOnly,
    this.quotaExceeded = false,
  });

  final int usedBytes;
  final int limitGb;
  final bool wifiOnly;
  final bool quotaExceeded;

  String _formatBytes(int bytes) {
    if (bytes >= StorageEvictionService.bytesPerGb) {
      return '${(bytes / StorageEvictionService.bytesPerGb).toStringAsFixed(2)} Go';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} Mo';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final ext = theme.extension<AppThemeExtension>();
    final limitBytes = limitGb * StorageEvictionService.bytesPerGb;
    final ratio = limitBytes > 0
        ? (usedBytes / limitBytes).clamp(0.0, 1.0)
        : 0.0;
    final barColor = quotaExceeded
        ? colorScheme.error
        : ratio >= 0.85
        ? (ext?.warning ?? Colors.amber)
        : colorScheme.primary;

    return Container(
      key: const ValueKey('storage-quota-card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: quotaExceeded
              ? colorScheme.error.withValues(alpha: 0.5)
              : colorScheme.outlineVariant.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.storage_rounded, size: 20, color: barColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Stockage hors ligne',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (wifiOnly)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.wifi_rounded,
                        size: 13,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Wi-Fi uniquement',
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            limitGb > 0
                ? '${_formatBytes(usedBytes)} / $limitGb Go'
                : '${_formatBytes(usedBytes)} • Illimité',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (limitGb > 0) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: ratio),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : (ext?.durationComponent ??
                          const Duration(milliseconds: 260)),
                curve: ext?.defaultCurve ?? Curves.easeOutCubic,
                builder: (context, animatedRatio, _) {
                  return LinearProgressIndicator(
                    value: animatedRatio,
                    minHeight: 7,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(barColor),
                  );
                },
              ),
            ),
          ],
          if (quotaExceeded) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 16,
                  color: colorScheme.error,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Quota dépassé (${StorageEvictionService.quotaExceededErrorCode}) : libérez ou déprotégez des chapitres.',
                    style: TextStyle(
                      color: colorScheme.error,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
