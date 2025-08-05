import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DailySummaryCard extends StatelessWidget {
  final DateTime date;
  final double totalCalories;
  final double targetCalories;
  final double protein;
  final double carbs;
  final double fat;

  const DailySummaryCard({
    super.key,
    required this.date,
    required this.totalCalories,
    required this.targetCalories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  @override
  Widget build(BuildContext context) {
    final progress = targetCalories > 0 ? totalCalories / targetCalories : 0.0;
    final remaining = targetCalories - totalCalories;
    final isOverTarget = totalCalories > targetCalories;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '每日摘要',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  DateFormat('M月d日').format(date),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 热量进度
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '热量摄入',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      '${totalCalories.toStringAsFixed(0)} / ${targetCalories.toStringAsFixed(0)} 大卡',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isOverTarget ? Colors.red : Theme.of(context).primaryColor,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      isOverTarget ? '超出' : '剩余',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      '${isOverTarget ? (totalCalories - targetCalories).toStringAsFixed(0) : remaining.toStringAsFixed(0)} 大卡',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isOverTarget ? Colors.red : Colors.orange,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 进度条
            LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(
                isOverTarget ? Colors.red : Theme.of(context).primaryColor,
              ),
            ),

            const SizedBox(height: 20),

            // 营养信息
            const Text(
              '营养素摄入',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNutrientColumn('蛋白质', protein, 'g', Colors.red[400]!),
                _buildNutrientColumn('碳水化合物', carbs, 'g', Colors.orange[400]!),
                _buildNutrientColumn('脂肪', fat, 'g', Colors.yellow[600]!),
              ],
            ),

            const SizedBox(height: 16),

            // 进度百分比
            Center(
              child: Text(
                '${(progress * 100).toStringAsFixed(1)}% ${isOverTarget ? '已超出目标' : '目标完成'}',
                style: TextStyle(
                  fontSize: 14,
                  color: isOverTarget ? Colors.red : Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutrientColumn(String label, double value, String unit, Color color) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Text(
              value.toStringAsFixed(1),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$label\n($unit)',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
} 