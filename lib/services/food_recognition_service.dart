import 'dart:io';
import 'dart:math';
import '../models/food_record.dart';

class FoodRecognitionService {
  static final FoodRecognitionService instance = FoodRecognitionService._internal();
  FoodRecognitionService._internal();
  
  // 模拟食物数据库
  static final List<Map<String, dynamic>> _foodDatabase = [
    {
      'name': '白米饭',
      'calories_per_100g': 130,
      'protein': 2.7,
      'carbs': 28.0,
      'fat': 0.3,
      'fiber': 0.4,
      'typical_serving': 150, // 典型份量（克）
    },
    {
      'name': '鸡胸肉',
      'calories_per_100g': 165,
      'protein': 31.0,
      'carbs': 0.0,
      'fat': 3.6,
      'fiber': 0.0,
      'typical_serving': 100,
    },
    {
      'name': '西兰花',
      'calories_per_100g': 34,
      'protein': 2.8,
      'carbs': 7.0,
      'fat': 0.4,
      'fiber': 2.6,
      'typical_serving': 200,
    },
    {
      'name': '苹果',
      'calories_per_100g': 52,
      'protein': 0.3,
      'carbs': 14.0,
      'fat': 0.2,
      'fiber': 2.4,
      'typical_serving': 180,
    },
    {
      'name': '香蕉',
      'calories_per_100g': 89,
      'protein': 1.1,
      'carbs': 23.0,
      'fat': 0.3,
      'fiber': 2.6,
      'typical_serving': 120,
    },
    {
      'name': '鸡蛋',
      'calories_per_100g': 155,
      'protein': 13.0,
      'carbs': 1.1,
      'fat': 11.0,
      'fiber': 0.0,
      'typical_serving': 50,
    },
    {
      'name': '牛奶',
      'calories_per_100g': 42,
      'protein': 3.4,
      'carbs': 5.0,
      'fat': 1.0,
      'fiber': 0.0,
      'typical_serving': 250,
    },
    {
      'name': '面包',
      'calories_per_100g': 265,
      'protein': 9.0,
      'carbs': 49.0,
      'fat': 3.2,
      'fiber': 2.7,
      'typical_serving': 30,
    },
    {
      'name': '土豆',
      'calories_per_100g': 77,
      'protein': 2.0,
      'carbs': 17.0,
      'fat': 0.1,
      'fiber': 2.2,
      'typical_serving': 150,
    },
    {
      'name': '牛肉',
      'calories_per_100g': 250,
      'protein': 26.0,
      'carbs': 0.0,
      'fat': 15.0,
      'fiber': 0.0,
      'typical_serving': 100,
    },
  ];
  
  // 模拟AI识别食物
  Future<List<FoodRecognitionResult>> recognizeFood(File imageFile) async {
    // 模拟网络延迟
    await Future.delayed(const Duration(seconds: 2));
    
    // 随机选择1-3种食物作为识别结果
    final random = Random();
    final numResults = random.nextInt(3) + 1;
    final selectedFoods = _foodDatabase.toList()..shuffle();
    
    List<FoodRecognitionResult> results = [];
    
    for (int i = 0; i < numResults; i++) {
      final food = selectedFoods[i];
      final confidence = 0.7 + random.nextDouble() * 0.3; // 70%-100%的置信度
      final servingVariation = 0.8 + random.nextDouble() * 0.4; // 份量变化
      final actualServing = (food['typical_serving'] * servingVariation).round();
      
      results.add(FoodRecognitionResult(
        foodName: food['name'],
        confidence: confidence,
        servingSize: actualServing.toDouble(),
        caloriesPerServing: (food['calories_per_100g'] * actualServing / 100).round().toDouble(),
        nutritionInfo: NutritionInfo(
          protein: food['protein'] * actualServing / 100,
          carbs: food['carbs'] * actualServing / 100,
          fat: food['fat'] * actualServing / 100,
          fiber: food['fiber'] * actualServing / 100,
        ),
      ));
    }
    
    // 按置信度排序
    results.sort((a, b) => b.confidence.compareTo(a.confidence));
    
    return results;
  }
  
  // 根据食物名称搜索
  List<FoodRecognitionResult> searchFood(String query) {
    final results = <FoodRecognitionResult>[];
    
    for (final food in _foodDatabase) {
      if (food['name'].toString().contains(query)) {
        results.add(FoodRecognitionResult(
          foodName: food['name'],
          confidence: 1.0,
          servingSize: food['typical_serving'].toDouble(),
          caloriesPerServing: (food['calories_per_100g'] * food['typical_serving'] / 100).toDouble(),
          nutritionInfo: NutritionInfo(
            protein: food['protein'] * food['typical_serving'] / 100,
            carbs: food['carbs'] * food['typical_serving'] / 100,
            fat: food['fat'] * food['typical_serving'] / 100,
            fiber: food['fiber'] * food['typical_serving'] / 100,
          ),
        ));
      }
    }
    
    return results;
  }
}

class FoodRecognitionResult {
  final String foodName;
  final double confidence;
  final double servingSize;
  final double caloriesPerServing;
  final NutritionInfo nutritionInfo;
  
  FoodRecognitionResult({
    required this.foodName,
    required this.confidence,
    required this.servingSize,
    required this.caloriesPerServing,
    required this.nutritionInfo,
  });
  
  FoodRecord toFoodRecord(String mealType) {
    return FoodRecord(
      foodName: foodName,
      calories: caloriesPerServing,
      protein: nutritionInfo.protein,
      carbs: nutritionInfo.carbs,
      fat: nutritionInfo.fat,
      fiber: nutritionInfo.fiber,
      timestamp: DateTime.now(),
      mealType: mealType,
      servingSize: servingSize,
    );
  }
}

class NutritionInfo {
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  
  NutritionInfo({
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
  });
} 