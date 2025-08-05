import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../providers/calorie_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/daily_summary_card.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  Map<String, double> _calorieData = {};

  @override
  void initState() {
    super.initState();
    _loadCalorieData();
  }

  Future<void> _loadCalorieData() async {
    final calorieProvider = context.read<CalorieProvider>();
    final startOfMonth = DateTime(_focusedDay.year, _focusedDay.month, 1);
    final endOfMonth = DateTime(_focusedDay.year, _focusedDay.month + 1, 0);
    
    final data = await calorieProvider.getCalorieStatsForWeek(startOfMonth);
    setState(() {
      _calorieData = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('热量日历'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.today),
            onPressed: () {
              setState(() {
                _selectedDay = DateTime.now();
                _focusedDay = DateTime.now();
              });
              context.read<CalorieProvider>().loadRecordsForDate(_selectedDay);
            },
          ),
        ],
      ),
      body: Consumer2<CalorieProvider, UserProvider>(
        builder: (context, calorieProvider, userProvider, child) {
          return Column(
            children: [
              // 日历组件
              Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TableCalendar(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _focusedDay,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  onDaySelected: _onDaySelected,
                  onPageChanged: (focusedDay) {
                    setState(() {
                      _focusedDay = focusedDay;
                    });
                    _loadCalorieData();
                  },
                  calendarStyle: CalendarStyle(
                    outsideDaysVisible: false,
                    selectedDecoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      shape: BoxShape.circle,
                    ),
                    todayDecoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.6),
                      shape: BoxShape.circle,
                    ),
                    markerDecoration: BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    titleTextStyle: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  calendarBuilders: CalendarBuilders(
                    markerBuilder: (context, date, events) {
                      return _buildCalorieMarker(date, userProvider.dailyCalorieTarget);
                    },
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // 选中日期的详细信息
              Expanded(
                child: _buildSelectedDayContent(calorieProvider, userProvider),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCalorieMarker(DateTime date, double targetCalories) {
    final dateKey = DateFormat('yyyy-MM-dd').format(date);
    final calories = _calorieData[dateKey] ?? 0;
    
    if (calories == 0) return const SizedBox.shrink();
    
    Color markerColor;
    if (calories > targetCalories * 1.2) {
      markerColor = Colors.red; // 超出目标很多
    } else if (calories > targetCalories) {
      markerColor = Colors.orange; // 超出目标
    } else if (calories > targetCalories * 0.8) {
      markerColor = Colors.green; // 接近目标
    } else {
      markerColor = Colors.blue; // 低于目标
    }
    
    return Positioned(
      bottom: 4,
      right: 4,
      child: Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: markerColor,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  Widget _buildSelectedDayContent(CalorieProvider calorieProvider, UserProvider userProvider) {
    final isToday = isSameDay(_selectedDay, DateTime.now());
    final isSelectedDayLoaded = isSameDay(_selectedDay, calorieProvider.selectedDate);
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 日期标题
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat('yyyy年M月d日').format(_selectedDay),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      DateFormat('EEEE', 'zh_CN').format(_selectedDay),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                if (isToday)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '今天',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // 加载指示器或内容
          Expanded(
            child: calorieProvider.isLoading && !isSelectedDayLoaded
                ? const Center(child: CircularProgressIndicator())
                : _buildDayDetails(calorieProvider, userProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildDayDetails(CalorieProvider calorieProvider, UserProvider userProvider) {
    if (!isSameDay(_selectedDay, calorieProvider.selectedDate)) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.info_outline,
              size: 48,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              '点击刷新按钮加载该日期的数据',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                context.read<CalorieProvider>().loadRecordsForDate(_selectedDay);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('加载数据'),
            ),
          ],
        ),
      );
    }

    final records = calorieProvider.todayRecords;
    
    if (records.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.no_food_outlined,
              size: 48,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              '当天没有食物记录',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 每日摘要卡片
          DailySummaryCard(
            date: _selectedDay,
            totalCalories: calorieProvider.todayTotalCalories,
            targetCalories: userProvider.dailyCalorieTarget,
            protein: calorieProvider.todayTotalProtein,
            carbs: calorieProvider.todayTotalCarbs,
            fat: calorieProvider.todayTotalFat,
          ),
          
          const SizedBox(height: 20),
          
          // 详细记录列表
          const Text(
            '详细记录',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          
          ...calorieProvider.mealGroups.entries.where((entry) => entry.value.isNotEmpty).map((entry) {
            return _buildMealGroup(entry.key, entry.value);
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildMealGroup(String mealType, List<dynamic> records) {
    final mealNames = {
      'breakfast': '早餐',
      'lunch': '午餐',
      'dinner': '晚餐',
      'snack': '零食',
    };

    final totalCalories = records.fold(0.0, (sum, record) => sum + record.calories);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  mealNames[mealType] ?? mealType,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${totalCalories.toStringAsFixed(0)} 大卡',
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...records.map((record) => _buildFoodItem(record)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodItem(dynamic record) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              record.foodName,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Text(
            '${record.calories.toStringAsFixed(0)} 大卡',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    setState(() {
      _selectedDay = selectedDay;
      _focusedDay = focusedDay;
    });
    
    // 自动加载选中日期的数据
    context.read<CalorieProvider>().loadRecordsForDate(selectedDay);
  }
} 