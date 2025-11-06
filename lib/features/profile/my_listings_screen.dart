import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../repositories/listings_repo.dart';
import '../../repositories/auth_repo.dart';
import '../listings/widgets/listing_card.dart';
import '../../models/listing.dart';

class MyListingsScreen extends ConsumerWidget {
  const MyListingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authRepo = ref.watch(authRepoProvider);
    if (authRepo == null) {
      return const Scaffold(
        body: Center(child: Text('يجب تسجيل الدخول')),
      );
    }

    final listingsRepo = ref.watch(listingsRepoProvider);
    final listingsStream = listingsRepo.myListingsStream(authRepo.id);

    return Scaffold(
      appBar: AppBar(title: const Text('إعلاناتي')),
      body: StreamBuilder<List<Listing>>(
        stream: listingsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('خطأ: ${snapshot.error}'));
          }

          final listings = snapshot.data ?? [];

          if (listings.isEmpty) {
            return const Center(child: Text('لا توجد إعلانات'));
          }

          return ListView.builder(
            itemCount: listings.length,
            itemBuilder: (context, index) {
              final listing = listings[index];
              return Card(
                child: ListTile(
                  title: Text(listing.title),
                  subtitle: Text('${listing.price} دينار - ${listing.status.value}'),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('تعديل'),
                      ),
                      PopupMenuItem(
                        value: listing.status == ListingStatus.active
                            ? 'pause'
                            : 'activate',
                        child: Text(listing.status == ListingStatus.active
                            ? 'إيقاف'
                            : 'تفعيل'),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('حذف', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                    onSelected: (value) async {
                      final listingsRepo = ref.read(listingsRepoProvider);
                      switch (value) {
                        case 'edit':
                          context.push('/listing/${listing.id}/edit');
                          break;
                        case 'pause':
                          await listingsRepo.toggleStatus(
                              listing.id, ListingStatus.paused);
                          break;
                        case 'activate':
                          await listingsRepo.toggleStatus(
                              listing.id, ListingStatus.active);
                          break;
                        case 'delete':
                          await listingsRepo.delete(listing.id);
                          break;
                      }
                    },
                  ),
                  onTap: () => context.push('/listing/${listing.id}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

