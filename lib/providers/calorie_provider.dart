import 'package:flutter/foundation.dart';
import '../models/food_record.dart';
import '../services/database_service.dart';

class CalorieProvider extends ChangeNotifier {
  List<FoodRecord> _todayRecords = [];
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  
  List<FoodRecord> get todayRecords => _todayRecords;
  DateTime get selectedDate => _selectedDate;
  bool get isLoading => _isLoading;
  
  double get todayTotalCalories {
    return _todayRecords.fold(0.0, (sum, record) => sum + record.calories);
  }
  
  double get todayTotalProtein {
    return _todayRecords.fold(0.0, (sum, record) => sum + (record.protein ?? 0));
  }
  
  double get todayTotalCarbs {
    return _todayRecords.fold(0.0, (sum, record) => sum + (record.carbs ?? 0));
  }
  
  double get todayTotalFat {
    return _todayRecords.fold(0.0, (sum, record) => sum + (record.fat ?? 0));
  }
  
  Map<String, List<FoodRecord>> get mealGroups {
    Map<String, List<FoodRecord>> groups = {
      'breakfast': [],
      'lunch': [],
      'dinner': [],
      'snack': [],
    };
    
    for (var record in _todayRecords) {
      groups[record.mealType]?.add(record);
    }
    
    return groups;
  }
  
  Future<void> loadRecordsForDate(DateTime date) async {
    _isLoading = true;
    _selectedDate = date;
    notifyListeners();
    
    try {
      _todayRecords = await DatabaseService.instance.getFoodRecordsForDate(date);
    } catch (e) {
      debugPrint('加载记录错误: $e');
      _todayRecords = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<bool> addFoodRecord(FoodRecord record) async {
    try {
      final id = await DatabaseService.instance.insertFoodRecord(record);
      final newRecord = record.copyWith(id: id);
      
      // 如果是今天的记录，添加到当前列表
      if (_isSameDay(record.timestamp, _selectedDate)) {
        _todayRecords.add(newRecord);
        _sortRecords();
        notifyListeners();
      }
      
      return true;
    } catch (e) {
      debugPrint('添加食物记录错误: $e');
      return false;
    }
  }
  
  Future<bool> deleteFoodRecord(int id) async {
    try {
      await DatabaseService.instance.deleteFoodRecord(id);
      _todayRecords.removeWhere((record) => record.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('删除食物记录错误: $e');
      return false;
    }
  }
  
  void _sortRecords() {
    _todayRecords.sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }
  
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }
  
  // 获取特定餐次的热量
  double getCaloriesForMeal(String mealType) {
    return _todayRecords
        .where((record) => record.mealType == mealType)
        .fold(0.0, (sum, record) => sum + record.calories);
  }
  
  // 获取日期范围内的统计数据
  Future<Map<String, double>> getCalorieStatsForWeek(DateTime startDate) async {
    try {
      final endDate = startDate.add(const Duration(days: 6));
      return await DatabaseService.instance.getCalorieStatsForDateRange(startDate, endDate);
    } catch (e) {
      debugPrint('获取周统计错误: $e');
      return {};
    }
  }
} 