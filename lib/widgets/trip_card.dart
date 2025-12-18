import 'package:flutter/material.dart';
import 'package:traveller_diary/app.dart';

class TripCard extends StatelessWidget {
  final String title;
  final String location;
  final String dateRange;
  final String description;
  final String imageUrl;
  final String entries;
  final String photos;

  const TripCard({
    Key? key,
    required this.title,
    required this.location,
    required this.dateRange,
    required this.description,
    required this.imageUrl,
    required this.entries,
    required this.photos,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Очищаємо посилання від зайвих пробілів
    final cleanImageUrl = imageUrl.trim();
    // Перевіряємо, чи це посилання на веб-зображення
    final isNetworkImage = cleanImageUrl.startsWith('http');

    return Card(
      clipBehavior: Clip.antiAlias,
      color: const Color(0xFF1F222E), // Темний колір картки
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 180,
            width: double.infinity,
            child: isNetworkImage
                ? Image.network(
                    cleanImageUrl,
                    fit: BoxFit.cover,
                    // Показуємо індикатор завантаження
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
                    // Обробка помилок (якщо фото видалене або нема інтернету)
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[900],
                        child: const Center(
                          child: Icon(Icons.broken_image, color: Colors.white24, size: 40),
                        ),
                      );
                    },
                  )
                : Image.asset(
                    cleanImageUrl,
                    fit: BoxFit.cover,
                    // Обробка помилок для локальних файлів
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[900],
                        child: const Center(
                          child: Icon(Icons.image_not_supported, color: Colors.white24, size: 40),
                        ),
                      );
                    },
                  ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                _InfoRow(icon: Icons.location_on, text: location),
                const SizedBox(height: 6),
                _InfoRow(icon: Icons.calendar_today, text: dateRange),
                const SizedBox(height: 12),
                Text(
                  description,
                  style: TextStyle(color: AppColors.text.withAlpha(204)),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _InfoRow(icon: Icons.article, text: entries),
                    const SizedBox(width: 16),
                    _InfoRow(icon: Icons.photo_camera, text: photos),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({Key? key, required this.icon, required this.text})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.text.withAlpha(204), size: 14),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(color: AppColors.text.withAlpha(204)),
        ),
      ],
    );
  }
}