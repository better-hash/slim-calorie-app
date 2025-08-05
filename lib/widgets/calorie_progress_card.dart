import 'package:flutter/material.dart';
import 'dart:math' as math;

class CalorieProgressCard extends StatelessWidget {
  final double consumedCalories;
  final double targetCalories;

  const CalorieProgressCard({
    super.key,
    required this.consumedCalories,
    required this.targetCalories,
  });

  @override
  Widget build(BuildContext context) {
    final progress = targetCalories > 0 ? consumedCalories / targetCalories : 0.0;
    final remaining = math.max(0, targetCalories - consumedCalories);
    final isOverTarget = consumedCalories > targetCalories;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 标题
            const Text(
              '今日热量摄入',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            // 圆形进度指示器
            SizedBox(
              width: 150,
              height: 150,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // 背景圆圈
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: CircularProgressIndicator(
                      value: 1.0,
                      strokeWidth: 12,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.grey[200]!),
                    ),
                  ),
                  // 进度圆圈
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: CircularProgressIndicator(
                      value: math.min(1.0, progress),
                      strokeWidth: 12,
                      backgroundColor: Colors.transparent,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isOverTarget ? Colors.red : Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                  // 中心文字
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        consumedCalories.toStringAsFixed(0),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: isOverTarget ? Colors.red : Theme.of(context).primaryColor,
                        ),
                      ),
                      Text(
                        '/ ${targetCalories.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                      const Text(
                        '大卡',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),

            // 统计信息
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatColumn(
                  '已摄入',
                  '${consumedCalories.toStringAsFixed(0)} 大卡',
                  isOverTarget ? Colors.red : Theme.of(context).primaryColor,
                ),
                _buildStatColumn(
                  isOverTarget ? '超出' : '剩余',
                  '${isOverTarget ? (consumedCalories - targetCalories).toStringAsFixed(0) : remaining.toStringAsFixed(0)} 大卡',
                  isOverTarget ? Colors.red : Colors.orange,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 进度条
            LinearProgressIndicator(
              value: math.min(1.0, progress),
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(
                isOverTarget ? Colors.red : Theme.of(context).primaryColor,
              ),
            ),

            const SizedBox(height: 8),

            // 进度百分比
            Text(
              '${(progress * 100).toStringAsFixed(1)}% ${isOverTarget ? '已超出目标' : '达成目标'}',
              style: TextStyle(
                fontSize: 12,
                color: isOverTarget ? Colors.red : Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
} 