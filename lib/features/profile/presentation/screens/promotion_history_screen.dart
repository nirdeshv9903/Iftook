import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iftook/helpers/app_colors.dart';
import '../../controllers/promotion_controller.dart';
import 'package:intl/intl.dart';

class PromotionHistoryScreen extends StatelessWidget {
  const PromotionHistoryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final PromotionController promotionController = Get.put(PromotionController());

    return Theme(
      data: ThemeData.dark(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Promotion History'),
          backgroundColor: AppColors.primaryColor,
          elevation: 0,
        ),
        body: Obx(() {
          if (promotionController.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (promotionController.promotionHistory.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 64,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No promotion history',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your promotion history will appear here',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: promotionController.promotionHistory.length,
            itemBuilder: (context, index) {
              final promotion = promotionController.promotionHistory[index];
              return _PromotionHistoryCard(promotion: promotion);
            },
          );
        }),
      ),
    );
  }
}

class _PromotionHistoryCard extends StatelessWidget {
  final Map<String, dynamic> promotion;

  const _PromotionHistoryCard({required this.promotion});

  @override
  Widget build(BuildContext context) {
    final startTime = DateTime.parse(promotion['startTime']);
    final endTime = DateTime.parse(promotion['endTime']);
    final status = promotion['status'] ?? 'unknown';
    final packageName = promotion['packageName'] ?? 'Unknown Package';
    final price = promotion['price'] ?? 0;
    final viewsCount = promotion['viewsCount'] ?? 0;
    final interactionsCount = promotion['interactionsCount'] ?? 0;

    Color statusColor;
    IconData statusIcon;
    String statusText;

    switch (status) {
      case 'active':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        statusText = 'Active';
        break;
      case 'expired':
        statusColor = Colors.orange;
        statusIcon = Icons.schedule;
        statusText = 'Expired';
        break;
      case 'cancelled':
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        statusText = 'Cancelled';
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.help;
        statusText = 'Unknown';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    packageName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        statusIcon,
                        size: 16,
                        color: statusColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.attach_money,
                  size: 16,
                  color: Colors.green,
                ),
                const SizedBox(width: 4),
                Text(
                  '₹$price',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.green,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.people,
                  size: 16,
                  color: Colors.blue,
                ),
                const SizedBox(width: 4),
                Text(
                  '$viewsCount views',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(
                  Icons.favorite,
                  size: 16,
                  color: Colors.red,
                ),
                const SizedBox(width: 4),
                Text(
                  '$interactionsCount interactions',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.schedule,
                  size: 16,
                  color: Colors.grey[400],
                ),
                const SizedBox(width: 4),
                Text(
                  'Started: ${DateFormat('MMM dd, yyyy HH:mm').format(startTime)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[400],
                  ),
                ),
                const Spacer(),
                Text(
                  'Ended: ${DateFormat('MMM dd, yyyy HH:mm').format(endTime)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[400],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Duration: ${endTime.difference(startTime).inHours} hours',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[400],
              ),
            ),
          ],
        ),
      ),
    );
  }
} 