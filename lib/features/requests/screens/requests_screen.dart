import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../widgets/request_card.dart';
import '../../../repositories/requests_repo.dart';
import '../../../models/request.dart';
import '../../common/empty_state.dart';

class RequestsScreen extends ConsumerWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsRepo = ref.watch(requestsRepoProvider);
    final requestsStream = requestsRepo.fetch();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الطلبات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/request/new'),
          ),
        ],
      ),
      body: StreamBuilder<List<Request>>(
        stream: requestsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('خطأ: ${snapshot.error}'));
          }

          final requests = snapshot.data ?? [];

          if (requests.isEmpty) {
            return const EmptyState(
              message: 'لا توجد طلبات متاحة',
              icon: Icons.search_off,
            );
          }

          return ListView.builder(
            physics: const ClampingScrollPhysics(), // Faster scrolling
            cacheExtent: 500, // Cache more for smoother scrolling
            itemCount: requests.length,
            itemBuilder: (context, index) {
              return RepaintBoundary(
                key: ValueKey('request_${requests[index].id}'),
                child: RequestCard(
                  request: requests[index],
                  onTap: () {
                    // Navigate to request details or chat
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

