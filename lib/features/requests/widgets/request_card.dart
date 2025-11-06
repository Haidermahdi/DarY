import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/request.dart';
import '../../../models/listing.dart';
import '../../../repositories/auth_repo.dart';
import '../../../repositories/chat_repo.dart';

class RequestCard extends ConsumerWidget {
  final Request request;
  final VoidCallback? onTap;

  const RequestCard({
    super.key,
    required this.request,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authRepo = ref.watch(authRepoProvider);
    final chatRepo = ref.watch(chatRepoProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final isRent = request.intent == RequestIntent.rent;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isRent ? colorScheme.primaryContainer : colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isRent ? 'إيجار' : 'شراء',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: isRent ? colorScheme.onPrimaryContainer : colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (request.propertyType != null)
                      Chip(
                        label: Text(
                          request.propertyType == PropertyType.apartment
                              ? 'شقة'
                              : request.propertyType == PropertyType.house
                                  ? 'بيت'
                                  : 'أرض',
                          style: const TextStyle(fontSize: 12),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 18, color: Colors.grey.shade600),
                    const SizedBox(width: 4),
                    Text(
                      '${request.city}${request.area != null ? " - ${request.area}" : ""}',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                if (request.budgetMin != null || request.budgetMax != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.attach_money, size: 18, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(
                        'الميزانية: ${request.budgetMin != null ? "${request.budgetMin?.toStringAsFixed(0)}" : "0"} - ${request.budgetMax != null ? "${request.budgetMax?.toStringAsFixed(0)}" : "غير محدد"} دينار',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ],
                if (request.bedroomsMin != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.bed, size: 18, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(
                        '${request.bedroomsMin} غرف على الأقل',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ],
                if (authRepo != null && authRepo.id != request.userId) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () async {
                        try {
                          final thread = await chatRepo.getOrCreateThread(
                            requestId: request.id,
                            participants: [authRepo.id, request.userId],
                          );
                          if (context.mounted) {
                            context.push('/chat/thread/${thread.id}');
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('خطأ: $e')),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: const Text('مراسلة صاحب الطلب'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

