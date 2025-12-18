import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:traveller_diary/app.dart';
import 'package:traveller_diary/features/trips/trips_provider.dart';

import 'package:traveller_diary/features/trips/add_edit_trip_dialog.dart';
import 'package:traveller_diary/features/trips/add_journal_entry_dialog.dart'; 

class TripDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> trip;
  final VoidCallback onBack;

  const TripDetailsScreen({
    Key? key,
    required this.trip,
    required this.onBack,
  }) : super(key: key);

  void _openEditDialog(BuildContext context, Map<String, dynamic> currentTrip) {
    showDialog(
      context: context,
      builder: (_) {
        return AddEditTripDialog(
          // Передаємо копію мапи, щоб уникнути помилок типів
          trip: Map<String, dynamic>.from(currentTrip),
        );
      },
    );
  }

  void _showDeleteConfirmation(BuildContext context, Map<String, dynamic> currentTrip) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: const Color(0xFF15171E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Delete Trip",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontSize: 15,
                      height: 1.4,
                      fontFamily: 'Inter',
                    ),
                    children: [
                      const TextSpan(text: 'Are you sure you want to delete "'),
                      TextSpan(
                        text: currentTrip['title'] ?? 'Trip',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                      ),
                      const TextSpan(text: '"? This action cannot be undone.'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFF1F2937),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: Colors.white.withOpacity(0.05)),
                        ),
                      ),
                      child: const Text("Cancel"),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        if (currentTrip['id'] != null) {
                          context.read<TripsProvider>().deleteTrip(currentTrip['id']);
                        }
                        onBack();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Trip deleted successfully')),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDC2626),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        "Delete",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openAddJournalDialog(BuildContext context, String tripId) {
    showDialog(
      context: context,
      builder: (_) => AddJournalEntryDialog(tripId: tripId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TripsProvider>(
      builder: (context, tripsProvider, child) {
        // Шукаємо оновлену версію поїздки
        Map<String, dynamic> currentTrip = trip;
        
        try {
          if (trip['id'] != null) {
            final found = tripsProvider.trips.firstWhere(
              (t) => t['id'].toString() == trip['id'].toString(),
              orElse: () => trip,
            );
            if (found is Map<String, dynamic>) {
              currentTrip = found;
            }
          }
        } catch (e) {
          debugPrint('Error finding updated trip: $e');
        }

        return Column(
          children: [
            _buildHeader(context, currentTrip),
            const SizedBox(height: 24),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    // Передаємо правильні параметри для побудови списку
                    child: _buildJournalEntries(context, tripsProvider, currentTrip['id']?.toString() ?? ''),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 1,
                    child: _buildPhotos(currentTrip),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, Map<String, dynamic> currentTrip) {
    final imageUrl = currentTrip['imageUrl'] ?? 'assets/images/paris.png';
    ImageProvider bgImage;
    
    final cleanUrl = imageUrl.trim();

    if (cleanUrl.startsWith('http')) {
      bgImage = NetworkImage(cleanUrl);
    } else {
      bgImage = AssetImage(cleanUrl);
    }

    return Container(
      height: 250.0,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: DecorationImage(
          image: bgImage,
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(0.4),
            BlendMode.darken,
          ),
          onError: (exception, stackTrace) {
            debugPrint('Error loading header image: $exception');
          },
        ),
        color: const Color(0xFF1F222E),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 16,
            left: 16,
            child: TextButton.icon(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              label: const Text(
                'Back',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
              ),
            ),
          ),
          Positioned(
            top: 16,
            right: 16,
            child: Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () => _openEditDialog(context, currentTrip),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit Trip'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.1),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => _showDeleteConfirmation(context, currentTrip),
                  icon: const Icon(Icons.delete, size: 16),
                  label: const Text('Delete Trip'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.withOpacity(0.8),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 24,
            left: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currentTrip['title'] ?? 'Title',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28.0,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(blurRadius: 2, color: Colors.black54),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.location_on,
                        color: Colors.white, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      currentTrip['location'] ?? 'Location',
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    const SizedBox(width: 20),
                    const Icon(Icons.calendar_today,
                        color: Colors.white, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      currentTrip['dateRange'] ?? 'Date',
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJournalEntries(BuildContext context, TripsProvider provider, String tripId) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Journal Entries',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            // Кнопка додавання запису
            IconButton(
              onPressed: () => _openAddJournalDialog(context, tripId),
              icon: const Icon(Icons.add_circle, color: Color(0xFFEF8354), size: 28),
              tooltip: 'Add Entry',
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: provider.isJournalLoading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFFEF8354)))
              : provider.journalEntries.isEmpty
                  ? Center(child: Text("No entries yet.", style: TextStyle(color: Colors.grey[600])))
                  : ListView.builder(
                      itemCount: provider.journalEntries.length,
                      itemBuilder: (context, index) {
                        final entry = provider.journalEntries[index];
                        return _buildJournalEntryCard(
                          date: entry['displayDate'] ?? 'Unknown Date',
                          title: entry['title'] ?? 'No Title',
                          content: entry['content'] ?? '',
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildPhotos(Map<String, dynamic> currentTrip) {
    final imageUrl = currentTrip['imageUrl'] ?? 'assets/images/paris.png';
    final cleanUrl = imageUrl.trim();
    final isNetwork = cleanUrl.startsWith('http');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Photos',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(8.0),
          child: SizedBox(
            height: 150,
            width: double.infinity,
            child: isNetwork
                ? Image.network(
                    cleanUrl,
                    key: ValueKey(cleanUrl),
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                          color: const Color(0xFFEF8354),
                        ),
                      );
                    },
                    errorBuilder: (ctx, err, stack) => Container(
                      color: Colors.grey[800],
                      child: const Center(
                        child: Icon(Icons.broken_image, color: Colors.grey),
                      ),
                    ),
                  )
                : Image.asset(
                    cleanUrl,
                    key: ValueKey(cleanUrl),
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) => Container(
                      color: Colors.grey[800],
                      child: const Center(
                        child: Icon(Icons.image_not_supported, color: Colors.grey),
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildJournalEntryCard(
      {required String date,
      required String title,
      required String content}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      color: const Color(0xFF1F222E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              date,
              style: TextStyle(
                fontWeight: FontWeight.normal,
                color: AppColors.text.withAlpha(150),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.text,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              content,
              style: TextStyle(
                color: AppColors.text.withAlpha(204),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}