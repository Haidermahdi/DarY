import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../widgets/listing_card.dart';
import '../widgets/filters_sheet.dart';
import '../../../repositories/listings_repo.dart';
import '../../../models/listing.dart';
import '../../common/empty_state.dart';

final listingsFiltersProvider = StateProvider<ListingsFilters?>((ref) => null);

class ListingsScreen extends ConsumerWidget {
  const ListingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(listingsFiltersProvider);
    final listingsRepo = ref.watch(listingsRepoProvider);
    final listingsStream = listingsRepo.fetch(filters: filters);

    return Scaffold(
      appBar: AppBar(
        title: const Text('العقارات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => showModalBottomSheet(
              context: context,
              builder: (context) => const FiltersSheet(),
            ),
          ),
        ],
      ),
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
            return const EmptyState(
              message: 'لا توجد عقارات متاحة',
              icon: Icons.home_outlined,
            );
          }

          return ListView.builder(
            itemCount: listings.length,
            itemBuilder: (context, index) {
              return ListingCard(
                listing: listings[index],
                onTap: () => context.push('/listing/${listings[index].id}'),
              );
            },
          );
        },
      ),
    );
  }
}

