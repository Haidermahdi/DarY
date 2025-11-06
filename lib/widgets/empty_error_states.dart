import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../l10n/app_localizations.dart';
import '../app/advanced_theme.dart';

/// 🚫 Empty State Widget

class EmptyState extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_rounded,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(DarYSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(DarYSpacing.xl),
              decoration: BoxDecoration(
                color: DarYAdvancedColors.primaryLight.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 64,
                color: DarYAdvancedColors.primary.withOpacity(0.5),
              ),
            ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
            
            const SizedBox(height: DarYSpacing.xl),
            
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn().slideY(begin: 0.2, end: 0),
            
            const SizedBox(height: DarYSpacing.sm),
            
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: DarYAdvancedColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 100.ms),
            
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: DarYSpacing.xl),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(actionLabel!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DarYAdvancedColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: DarYSpacing.xl,
                    vertical: DarYSpacing.md,
                  ),
                ),
              ).animate().fadeIn(delay: 200.ms).scale(),
            ],
          ],
        ),
      ),
    );
  }
}

/// ❌ Error State Widget

class ErrorState extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const ErrorState({
    super.key,
    this.title = 'حدث خطأ!',
    this.message = 'عذراً، حدث خطأ أثناء تحميل البيانات',
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(DarYSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(DarYSpacing.xl),
              decoration: BoxDecoration(
                color: DarYAdvancedColors.error.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 64,
                color: DarYAdvancedColors.error.withOpacity(0.7),
              ),
            ).animate().shake(duration: 500.ms),
            
            const SizedBox(height: DarYSpacing.xl),
            
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: DarYAdvancedColors.error,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(),
            
            const SizedBox(height: DarYSpacing.sm),
            
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: DarYAdvancedColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 100.ms),
            
            if (onRetry != null) ...[
              const SizedBox(height: DarYSpacing.xl),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('إعادة المحاولة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DarYAdvancedColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: DarYSpacing.xl,
                    vertical: DarYSpacing.md,
                  ),
                ),
              ).animate().fadeIn(delay: 200.ms).scale(),
            ],
          ],
        ),
      ),
    );
  }
}

/// 📡 No Internet State

class NoInternetState extends StatelessWidget {
  final VoidCallback? onRetry;

  const NoInternetState({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ErrorState(
      title: 'لا يوجد اتصال بالإنترنت',
      message: 'يرجى التحقق من اتصالك بالإنترنت والمحاولة مرة أخرى',
      onRetry: onRetry,
    );
  }
}

