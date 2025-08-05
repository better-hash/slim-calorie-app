import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import '../services/food_recognition_service.dart';
import '../providers/calorie_provider.dart';
import '../widgets/food_recognition_result_card.dart';

class CameraScreen extends StatefulWidget {
  final String? mealType;
  
  const CameraScreen({super.key, this.mealType});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  List<FoodRecognitionResult>? _recognitionResults;
  bool _isRecognizing = false;
  String _selectedMealType = 'breakfast';

  @override
  void initState() {
    super.initState();
    _selectedMealType = widget.mealType ?? _getCurrentMealType();
  }

  String _getCurrentMealType() {
    final hour = DateTime.now().hour;
    if (hour < 10) return 'breakfast';
    if (hour < 14) return 'lunch';
    if (hour < 18) return 'dinner';
    return 'snack';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('拍照识别食物'),
        centerTitle: true,
        actions: [
          if (_selectedImage != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _resetCamera,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 餐次选择
            _buildMealTypeSelector(),
            const SizedBox(height: 20),

            // 相机区域
            _buildCameraSection(),
            const SizedBox(height: 20),

            // 识别结果
            if (_recognitionResults != null) ...[
              _buildRecognitionResults(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMealTypeSelector() {
    final mealTypes = {
      'breakfast': '早餐',
      'lunch': '午餐',
      'dinner': '晚餐',
      'snack': '零食',
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '选择餐次',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: mealTypes.entries.map((entry) {
                final isSelected = _selectedMealType == entry.key;
                return ChoiceChip(
                  label: Text(entry.value),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() {
                      _selectedMealType = entry.key;
                    });
                  },
                  selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
                  labelStyle: TextStyle(
                    color: isSelected ? Theme.of(context).primaryColor : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (_selectedImage == null) ...[
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.camera_alt,
                      size: 50,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '请拍摄或选择食物照片',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  _selectedImage!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isRecognizing ? null : () => _takePhoto(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('拍照'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isRecognizing ? null : () => _takePhoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('相册'),
                  ),
                ),
              ],
            ),
            if (_selectedImage != null && !_isRecognizing) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _recognizeFood,
                  icon: const Icon(Icons.search),
                  label: const Text('识别食物'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                  ),
                ),
              ),
            ],
            if (_isRecognizing) ...[
              const SizedBox(height: 16),
              const Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 8),
                  Text('正在识别食物...'),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecognitionResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '识别结果',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ..._recognitionResults!.map((result) {
          return FoodRecognitionResultCard(
            result: result,
            mealType: _selectedMealType,
            onAdd: (foodRecord) => _addFoodRecord(foodRecord),
          );
        }).toList(),
      ],
    );
  }

  Future<void> _takePhoto(ImageSource source) async {
    // 检查权限
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (status != PermissionStatus.granted) {
        _showPermissionDialog('相机权限被拒绝，请在设置中开启相机权限');
        return;
      }
    }

    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _recognitionResults = null;
        });
      }
    } catch (e) {
      _showErrorDialog('获取图片失败: $e');
    }
  }

  Future<void> _recognizeFood() async {
    if (_selectedImage == null) return;

    setState(() {
      _isRecognizing = true;
      _recognitionResults = null;
    });

    try {
      final results = await FoodRecognitionService.instance.recognizeFood(_selectedImage!);
      setState(() {
        _recognitionResults = results;
      });
    } catch (e) {
      _showErrorDialog('识别失败: $e');
    } finally {
      setState(() {
        _isRecognizing = false;
      });
    }
  }

  void _resetCamera() {
    setState(() {
      _selectedImage = null;
      _recognitionResults = null;
      _isRecognizing = false;
    });
  }

  Future<void> _addFoodRecord(foodRecord) async {
    final calorieProvider = context.read<CalorieProvider>();
    final success = await calorieProvider.addFoodRecord(foodRecord);
    
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('食物记录添加成功'),
          backgroundColor: Colors.green,
        ),
      );
      
      // 如果是从首页跳转过来的，返回首页
      if (widget.mealType != null) {
        Navigator.of(context).pop();
      }
    } else if (mounted) {
      _showErrorDialog('添加食物记录失败');
    }
  }

  void _showPermissionDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('权限提示'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings();
            },
            child: const Text('去设置'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('错误'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
} 