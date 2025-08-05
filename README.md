 

一款专为减重人群设计的热量追踪应用，支持拍照识别食物热量，帮助用户控制每日热量摄入。

## 功能特性

### 🎯 核心功能
- **个人信息管理**: 设置体重、性别、身高、活动水平等个人信息
- **智能热量计算**: 基于用户信息自动计算每日热量需求（BMR + TDEE）
- **拍照识别食物**: 使用相机拍摄食物，AI识别食物类型和热量
- **热量记录**: 记录每日各餐次的热量摄入
- **日历查看**: 查看历史热量摄入记录和趋势

### 📱 用户界面
- **首页Dashboard**: 显示每日热量进度、营养摄入统计
- **拍照识别页**: 选择餐次，拍照识别食物，调整份量
- **日历页面**: 查看历史记录，分析摄入趋势
- **个人中心**: 设置和编辑个人信息

### 🧮 智能计算
- **BMR计算**: 使用Mifflin-St Jeor公式计算基础代谢率
- **TDEE计算**: 基于活动水平计算每日总能量消耗
- **减重建议**: 根据目标体重自动计算建议热量摄入

### 💾 本地存储
- **SQLite数据库**: 所有数据本地存储，保护用户隐私
- **离线使用**: 无需网络连接即可正常使用

## 技术栈

- **框架**: Flutter 3.0+
- **状态管理**: Provider
- **数据库**: SQLite (sqflite)
- **相机功能**: camera + image_picker
- **UI组件**: Material Design + 自定义组件
- **日历组件**: table_calendar
- **权限管理**: permission_handler

## 安装和运行

### 环境要求
- Flutter SDK 3.0.0 或更高版本
- Dart 2.17.0 或更高版本
- Android Studio / VS Code
- Android SDK (用于Android开发)
- Xcode (用于iOS开发，仅macOS)

### 运行步骤

1. **克隆项目**
```bash
git clone <repository-url>
cd calorie_tracker
```

2. **安装依赖**
```bash
flutter pub get
```

3. **生成代码**
```bash
flutter packages pub run build_runner build
```

4. **运行应用**
```bash
# Android
flutter run

# iOS (仅macOS)
flutter run -d ios
```

## 项目结构

```
lib/
├── main.dart                 # 应用入口
├── models/                   # 数据模型
│   ├── user_model.dart      # 用户信息模型
│   └── food_record.dart     # 食物记录模型
├── providers/               # 状态管理
│   ├── user_provider.dart   # 用户状态管理
│   └── calorie_provider.dart # 热量记录状态管理
├── services/                # 服务层
│   ├── database_service.dart # 数据库服务
│   └── food_recognition_service.dart # 食物识别服务
├── screens/                 # 页面
│   ├── home_screen.dart     # 首页
│   ├── profile_screen.dart  # 个人信息页
│   ├── camera_screen.dart   # 拍照识别页
│   └── calendar_screen.dart # 日历页
└── widgets/                 # 自定义组件
    ├── calorie_progress_card.dart # 热量进度卡片
    ├── meal_section.dart     # 餐次组件
    ├── quick_stats_card.dart # 营养统计卡片
    ├── daily_summary_card.dart # 每日摘要卡片
    └── food_recognition_result_card.dart # 识别结果卡片
```

## 核心算法

### BMR计算（基础代谢率）
使用Mifflin-St Jeor公式：
- **男性**: BMR = 10 × 体重(kg) + 6.25 × 身高(cm) - 5 × 年龄 + 5
- **女性**: BMR = 10 × 体重(kg) + 6.25 × 身高(cm) - 5 × 年龄 - 161

### TDEE计算（每日总消耗）
BMR × 活动系数：
- 久坐: 1.2
- 轻度活动: 1.375
- 中度活动: 1.55
- 高度活动: 1.725
- 极高活动: 1.9

### 减重热量计算
- 健康减重：每周0.5kg，需要每日500大卡热量赤字
- 目标热量 = TDEE - 热量赤字

## 功能截图

### 主要界面
1. **首页**: 热量进度、营养统计、餐次记录
2. **拍照识别**: 选择餐次、拍照、识别结果、调整份量
3. **日历**: 历史记录、趋势分析
4. **个人中心**: 信息设置、数据分析

## 开发计划

### 已完成功能 ✅
- [x] 用户信息管理和BMR/TDEE计算
- [x] 拍照识别食物功能（模拟）
- [x] 热量记录和统计
- [x] 日历查看历史记录
- [x] 本地数据库存储
- [x] 现代化UI设计

### 待扩展功能 🚀
- [ ] 真实的AI食物识别API集成
- [ ] 更多食物数据库
- [ ] 运动记录和消耗计算
- [ ] 体重趋势图表
- [ ] 数据导出功能
- [ ] 社交分享功能
- [ ] 多语言支持

## 贡献指南

欢迎提交Issue和Pull Request来改进这个项目！

### 开发规范
- 遵循Flutter官方代码规范
- 提交前请运行 `flutter analyze`
- 确保所有测试通过
- 提交信息请使用中文

## 许可证

MIT License - 详见 LICENSE 文件

## 联系方式

如有问题或建议，请通过以下方式联系：
- 提交 GitHub Issue
- 发送邮件至开发者邮箱

---

**注意**: 这是一个演示项目，食物识别功能目前使用模拟数据。在生产环境中，建议集成真实的食物识别API服务。 