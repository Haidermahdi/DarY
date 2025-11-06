import 'package:flutter/material.dart';
import '../../../app/advanced_theme.dart';
import '../../../models/listing.dart';

/// 🏠 Amenities Grid
/// Display property features in a grid layout

class AmenitiesGrid extends StatelessWidget {
  final Listing listing;

  const AmenitiesGrid({
    super.key,
    required this.listing,
  });

  @override
  Widget build(BuildContext context) {
    final amenities = _buildAmenitiesList();

    if (amenities.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'المرافق والمميزات',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: DarYAdvancedColors.textDark,
          ),
        ),
        const SizedBox(height: DarYSpacing.md),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: DarYSpacing.md,
          crossAxisSpacing: DarYSpacing.md,
          childAspectRatio: 1.2,
          children: amenities.map((amenity) => _buildAmenityItem(amenity)).toList(),
        ),
      ],
    );
  }

  List<_AmenityItem> _buildAmenitiesList() {
    final List<_AmenityItem> items = [];

    // Bedrooms
    if (listing.bedrooms != null && listing.bedrooms! > 0) {
      items.add(_AmenityItem(
        icon: Icons.bed_rounded,
        label: '${listing.bedrooms} غرف نوم',
        color: DarYAdvancedColors.primary,
      ));
    }

    // Bathrooms
    if (listing.bathrooms != null && listing.bathrooms! > 0) {
      items.add(_AmenityItem(
        icon: Icons.bathtub_rounded,
        label: '${listing.bathrooms} حمام',
        color: Colors.blue,
      ));
    }

    // Area
    final areaValue = listing.areaSize ?? 0;
    if (areaValue > 0) {
      items.add(_AmenityItem(
        icon: Icons.square_foot_rounded,
        label: '${areaValue.toStringAsFixed(0)} م²',
        color: Colors.orange,
      ));
    }

    // Year Built
    if (listing.yearBuilt != null) {
      items.add(_AmenityItem(
        icon: Icons.calendar_today_rounded,
        label: 'بناء ${listing.yearBuilt}',
        color: Colors.purple,
      ));
    }

    // Parking
    if (listing.hasParking ?? false) {
      items.add(_AmenityItem(
        icon: Icons.local_parking_rounded,
        label: 'موقف سيارة',
        color: Colors.green,
      ));
    }

    // AC
    if (listing.hasAC ?? false) {
      items.add(_AmenityItem(
        icon: Icons.ac_unit_rounded,
        label: 'تكييف',
        color: Colors.lightBlue,
      ));
    }

    // Garden
    if (listing.hasGarden ?? false) {
      items.add(_AmenityItem(
        icon: Icons.yard_rounded,
        label: 'حديقة',
        color: Colors.lightGreen,
      ));
    }

    // Pool
    if (listing.hasPool ?? false) {
      items.add(_AmenityItem(
        icon: Icons.pool_rounded,
        label: 'مسبح',
        color: Colors.cyan,
      ));
    }

    // Security
    if (listing.hasSecurity ?? false) {
      items.add(_AmenityItem(
        icon: Icons.security_rounded,
        label: 'أمن وحراسة',
        color: Colors.red,
      ));
    }

    // Elevator
    if (listing.hasElevator ?? false) {
      items.add(_AmenityItem(
        icon: Icons.elevator_rounded,
        label: 'مصعد',
        color: Colors.deepPurple,
      ));
    }

    // Balcony
    if (listing.hasBalcony ?? false) {
      items.add(_AmenityItem(
        icon: Icons.balcony_rounded,
        label: 'شرفة',
        color: Colors.teal,
      ));
    }

    // Furnished
    if (listing.isFurnished ?? false) {
      items.add(_AmenityItem(
        icon: Icons.chair_rounded,
        label: 'مفروش',
        color: Colors.brown,
      ));
    }

    return items;
  }

  Widget _buildAmenityItem(_AmenityItem amenity) {
    return Container(
      decoration: BoxDecoration(
        color: amenity.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(DarYRadius.md),
        border: Border.all(
          color: amenity.color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            amenity.icon,
            color: amenity.color,
            size: 32,
          ),
          const SizedBox(height: 4),
          Text(
            amenity.label,
            style: const TextStyle(
              fontSize: 11,
              color: DarYAdvancedColors.textDark,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _AmenityItem {
  final IconData icon;
  final String label;
  final Color color;

  _AmenityItem({
    required this.icon,
    required this.label,
    required this.color,
  });
}

