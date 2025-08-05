import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../models/user_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _targetWeightController = TextEditingController();
  
  String _selectedGender = 'male';
  String _selectedActivityLevel = 'sedentary';

  final Map<String, String> _genderOptions = {
    'male': '男性',
    'female': '女性',
  };

  final Map<String, String> _activityOptions = {
    'sedentary': '久坐（很少运动）',
    'light': '轻度活动（每周1-3天运动）',
    'moderate': '中度活动（每周3-5天运动）',
    'active': '高度活动（每周6-7天运动）',
    'very_active': '极高活动（每天2次运动或重体力劳动）',
  };

  @override
  void initState() {
    super.initState();
    _loadExistingData();
  }

  void _loadExistingData() {
    final userProvider = context.read<UserProvider>();
    final user = userProvider.user;
    
    if (user != null) {
      _nameController.text = user.name;
      _ageController.text = user.age.toString();
      _heightController.text = user.height.toString();
      _weightController.text = user.weight.toString();
      _targetWeightController.text = user.targetWeight.toString();
      _selectedGender = user.gender;
      _selectedActivityLevel = user.activityLevel;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('个人信息'),
        centerTitle: true,
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 头像和基本信息
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Theme.of(context).primaryColor,
                          child: Icon(
                            Icons.person,
                            size: 50,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          userProvider.hasUser ? '编辑个人信息' : '设置个人信息',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // 姓名
                  _buildInputField(
                    controller: _nameController,
                    label: '姓名',
                    icon: Icons.person_outline,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '请输入姓名';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // 性别选择
                  _buildSectionTitle('性别'),
                  const SizedBox(height: 8),
                  Row(
                    children: _genderOptions.entries.map((entry) {
                      return Expanded(
                        child: RadioListTile<String>(
                          title: Text(entry.value),
                          value: entry.key,
                          groupValue: _selectedGender,
                          onChanged: (value) {
                            setState(() {
                              _selectedGender = value!;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // 年龄和身高
                  Row(
                    children: [
                      Expanded(
                        child: _buildInputField(
                          controller: _ageController,
                          label: '年龄',
                          icon: Icons.cake_outlined,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '请输入年龄';
                            }
                            final age = int.tryParse(value);
                            if (age == null || age < 16 || age > 100) {
                              return '请输入有效年龄';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildInputField(
                          controller: _heightController,
                          label: '身高 (cm)',
                          icon: Icons.height,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '请输入身高';
                            }
                            final height = double.tryParse(value);
                            if (height == null || height < 100 || height > 250) {
                              return '请输入有效身高';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 体重和目标体重
                  Row(
                    children: [
                      Expanded(
                        child: _buildInputField(
                          controller: _weightController,
                          label: '当前体重 (kg)',
                          icon: Icons.monitor_weight_outlined,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '请输入体重';
                            }
                            final weight = double.tryParse(value);
                            if (weight == null || weight < 30 || weight > 300) {
                              return '请输入有效体重';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildInputField(
                          controller: _targetWeightController,
                          label: '目标体重 (kg)',
                          icon: Icons.flag_outlined,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '请输入目标体重';
                            }
                            final targetWeight = double.tryParse(value);
                            if (targetWeight == null || targetWeight < 30 || targetWeight > 300) {
                              return '请输入有效目标体重';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 活动水平
                  _buildSectionTitle('活动水平'),
                  const SizedBox(height: 8),
                  ..._activityOptions.entries.map((entry) {
                    return RadioListTile<String>(
                      title: Text(entry.value),
                      value: entry.key,
                      groupValue: _selectedActivityLevel,
                      onChanged: (value) {
                        setState(() {
                          _selectedActivityLevel = value!;
                        });
                      },
                    );
                  }).toList(),
                  const SizedBox(height: 32),

                  // 保存按钮
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: userProvider.isLoading ? null : _saveProfile,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: userProvider.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              '保存信息',
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ),

                  // 显示计算结果
                  if (userProvider.hasUser) ...[
                    const SizedBox(height: 32),
                    _buildCalculationResults(userProvider),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildCalculationResults(UserProvider userProvider) {
    final user = userProvider.user!;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '个人数据分析',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildResultRow('基础代谢率 (BMR)', '${user.bmr.toStringAsFixed(0)} 大卡'),
            _buildResultRow('每日总消耗 (TDEE)', '${user.tdee.toStringAsFixed(0)} 大卡'),
            _buildResultRow('建议摄入热量', '${user.targetCalories.toStringAsFixed(0)} 大卡'),
            const SizedBox(height: 8),
            Text(
              user.weight > user.targetWeight 
                  ? '建议每日热量赤字：${(user.tdee - user.targetCalories).toStringAsFixed(0)} 大卡'
                  : '已达到目标体重，保持当前饮食即可',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final userProvider = context.read<UserProvider>();
    final now = DateTime.now();

    final user = UserModel(
      id: userProvider.user?.id,
      name: _nameController.text.trim(),
      age: int.parse(_ageController.text),
      gender: _selectedGender,
      height: double.parse(_heightController.text),
      weight: double.parse(_weightController.text),
      activityLevel: _selectedActivityLevel,
      targetWeight: double.parse(_targetWeightController.text),
      createdAt: userProvider.user?.createdAt ?? now,
      updatedAt: now,
    );

    final success = await userProvider.saveUser(user);
    
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('个人信息保存成功'),
          backgroundColor: Colors.green,
        ),
      );
      if (!userProvider.hasUser) {
        Navigator.of(context).pop();
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('保存失败，请重试'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _targetWeightController.dispose();
    super.dispose();
  }
} 