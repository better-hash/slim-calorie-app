import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

class UserProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get hasUser => _user != null;
  
  Future<void> loadUser() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _user = await DatabaseService.instance.getUser();
    } catch (e) {
      debugPrint('加载用户信息错误: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<bool> saveUser(UserModel user) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      if (_user == null) {
        // 新用户
        final id = await DatabaseService.instance.insertUser(user);
        _user = user.copyWith(id: id);
      } else {
        // 更新现有用户
        await DatabaseService.instance.updateUser(user);
        _user = user;
      }
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('保存用户信息错误: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  void updateWeight(double newWeight) {
    if (_user != null) {
      _user = _user!.copyWith(
        weight: newWeight,
        updatedAt: DateTime.now(),
      );
      saveUser(_user!);
    }
  }
  
  double get dailyCalorieTarget {
    return _user?.targetCalories ?? 2000;
  }
  
  double get bmr {
    return _user?.bmr ?? 0;
  }
  
  double get tdee {
    return _user?.tdee ?? 0;
  }
} 