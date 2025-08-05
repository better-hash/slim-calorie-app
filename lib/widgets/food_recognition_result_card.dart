import 'package:flutter/material.dart';
import '../services/food_recognition_service.dart';

class FoodRecognitionResultCard extends StatefulWidget {
  final FoodRecognitionResult result;
  final String mealType;
  final Function(dynamic) onAdd;

  const FoodRecognitionResultCard({
    super.key,
    required this.result,
    required this.mealType,
    required this.onAdd,
  });

  @override
  State<FoodRecognitionResultCard> createState() => _FoodRecognitionResultCardState();
}

class _FoodRecognitionResultCardState extends State<FoodRecognitionResultCard> {
  late double _servingSize;
  late double _calories;

  @override
  void initState() {
    super.initState();
    _servingSize = widget.result.servingSize;
    _calories = widget.result.caloriesPerServing;
  }

  void _updateCalories() {
    final ratio = _servingSize / widget.result.servingSize;
    setState(() {
      _calories = widget.result.caloriesPerServing * ratio;
    });
  }

  @override
  Widget build(BuildContext context) {
    final confidence = widget.result.confidence;
    final confidenceColor = confidence >= 0.8 
        ? Colors.green 
        : confidence >= 0.6 
        ? Colors.orange 
        : Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 食物名称和置信度
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.result.foodName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: confidenceColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: confidenceColor),
                  ),
                  child: Text(
                    '${(confidence * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      color: confidenceColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 热量信息
            Container(
              padding: const EdgeInsets.all(12),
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
                      const Text(
                        '热量',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        '${_calories.toStringAsFixed(0)} 大卡',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        '份量',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        '${_servingSize.toStringAsFixed(0)} g',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // 营养信息
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNutrientInfo('蛋白质', widget.result.nutritionInfo.protein * (_servingSize / widget.result.servingSize)),
                _buildNutrientInfo('碳水', widget.result.nutritionInfo.carbs * (_servingSize / widget.result.servingSize)),
                _buildNutrientInfo('脂肪', widget.result.nutritionInfo.fat * (_servingSize / widget.result.servingSize)),
              ],
            ),

            const SizedBox(height: 16),

            // 份量调节
            const Text(
              '调整份量',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      _servingSize = (_servingSize - 10).clamp(10, 1000);
                    });
                    _updateCalories();
                  },
                  icon: const Icon(Icons.remove_circle_outline),
                  color: Theme.of(context).primaryColor,
                ),
                Expanded(
                  child: Slider(
                    value: _servingSize,
                    min: 10,
                    max: 500,
                    divisions: 49,
                    label: '${_servingSize.toStringAsFixed(0)}g',
                    onChanged: (value) {
                      setState(() {
                        _servingSize = value;
                      });
                      _updateCalories();
                    },
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _servingSize = (_servingSize + 10).clamp(10, 1000);
                    });
                    _updateCalories();
                  },
                  icon: const Icon(Icons.add_circle_outline),
                  color: Theme.of(context).primaryColor,
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 添加按钮
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  final adjustedResult = FoodRecognitionResult(
                    foodName: widget.result.foodName,
                    confidence: widget.result.confidence,
                    servingSize: _servingSize,
                    caloriesPerServing: _calories,
                    nutritionInfo: NutritionInfo(
                      protein: widget.result.nutritionInfo.protein * (_servingSize / widget.result.servingSize),
                      carbs: widget.result.nutritionInfo.carbs * (_servingSize / widget.result.servingSize),
                      fat: widget.result.nutritionInfo.fat * (_servingSize / widget.result.servingSize),
                      fiber: widget.result.nutritionInfo.fiber * (_servingSize / widget.result.servingSize),
                    ),
                  );
                  
                  final foodRecord = adjustedResult.toFoodRecord(widget.mealType);
                  widget.onAdd(foodRecord);
                },
                icon: const Icon(Icons.add),
                label: const Text('添加到记录'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutrientInfo(String label, double value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        Text(
          '${value.toStringAsFixed(1)}g',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
} 