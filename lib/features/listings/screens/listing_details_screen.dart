import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../../../models/listing.dart';
import '../../../repositories/listings_repo.dart';
import '../../../repositories/auth_repo.dart';
import '../../../repositories/chat_repo.dart';
import '../../common/app_button.dart';
import '../../common/empty_state.dart';
import '../../common/loaders.dart';

class ListingDetailsScreen extends ConsumerWidget {
  final String listingId;

  const ListingDetailsScreen({super.key, required this.listingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listingsRepo = ref.watch(listingsRepoProvider);
    final authRepo = ref.watch(authRepoProvider);
    final chatRepo = ref.watch(chatRepoProvider);

    return FutureBuilder<Listing?>(
      future: listingsRepo.getById(listingId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: PageLoader());
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(message: 'الإعلان غير موجود'),
          );
        }

        final listing = snapshot.data!;
        final currentUserId = authRepo?.id;

        return Scaffold(
          appBar: AppBar(title: const Text('تفاصيل العقار')),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (listing.images.isNotEmpty)
                  CarouselSlider.builder(
                    itemCount: listing.images.length,
                    itemBuilder: (context, index, realIndex) {
                      return CachedNetworkImage(
                        imageUrl: listing.images[index],
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            const Center(child: CircularProgressIndicator()),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      );
                    },
                    options: CarouselOptions(
                      height: 300,
                      viewportFraction: 1.0,
                      enableInfiniteScroll: false,
                    ),
                  )
                else
                  Container(
                    height: 300,
                    color: Colors.grey[300],
                    child: const Center(child: Icon(Icons.image, size: 64)),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        listing.title,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${listing.city}${listing.area != null ? " - ${listing.area}" : ""}',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'السعر',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                Text(
                                  '${listing.price.toStringAsFixed(0)} دينار',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(
                                        color:
                                            Theme.of(context).primaryColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ],
                            ),
                            Text(
                              listing.type == ListingType.rent ? 'إيجار' : 'بيع',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'الوصف',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        listing.description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'المواصفات',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      if (listing.bedrooms != null)
                        ListTile(
                          leading: const Icon(Icons.bed),
                          title: const Text('عدد الغرف'),
                          trailing: Text('${listing.bedrooms}'),
                        ),
                      if (listing.bathrooms != null)
                        ListTile(
                          leading: const Icon(Icons.bathroom),
                          title: const Text('عدد الحمامات'),
                          trailing: Text('${listing.bathrooms}'),
                        ),
                      ListTile(
                        leading: const Icon(Icons.check_circle),
                        title: const Text('مفروش'),
                        trailing: Text(listing.furnished ? 'نعم' : 'لا'),
                      ),
                      if (listing.locationText != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          'الموقع',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(listing.locationText!),
                      ],
                      if (listing.amenities.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Text(
                          'المميزات',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: listing.amenities.map((amenity) {
                            return Chip(label: Text(amenity));
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 32),
                      if (currentUserId != null &&
                          currentUserId != listing.ownerId)
                        AppButton(
                          text: 'مراسلة المالك',
                          onPressed: () async {
                            if (currentUserId != null) {
                              try {
                                final thread = await chatRepo.getOrCreateThread(
                                  listingId: listing.id,
                                  participants: [currentUserId, listing.ownerId],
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
                            }
                          },
                        ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

