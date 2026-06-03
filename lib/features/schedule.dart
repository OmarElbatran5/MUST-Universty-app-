import 'package:flutter/material.dart';
import 'package:uni/models/user_data.dart';
import 'package:uni/models/app_state.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = UserData.currentUser;
    bool isArabic = AppState.localeNotifier.value.languageCode == 'ar';

    // Define the days of the week for the table headers
    final List<String> days = isArabic
        ? ["الأحد", "الاثنين", "الثلاثاء", "الأربعاء", "الخميس"]
        : ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday"];

    final List<String> englishDays = [
      "Sunday",
      "Monday",
      "Tuesday",
      "Wednesday",
      "Thursday"
    ];

    return DefaultTabController(
      length: days.length,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(isArabic ? "الجدول الدراسي" : "University Table"),
          centerTitle: true,
          backgroundColor: Colors.indigo[900],
          foregroundColor: Colors.white,
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: Colors.orangeAccent,
            indicatorWeight: 3,
            tabs: days.map((day) => Tab(text: day)).toList(),
          ),
        ),
        body: user == null
            ? _buildEmptyState(isArabic)
            : TabBarView(
                children: englishDays.map((dayName) {
                  // Filter classes for the specific day
                  final dailyClasses = user.schedule
                      .where((item) =>
                          item.day.toLowerCase() == dayName.toLowerCase())
                      .toList();

                  return _buildDayList(dailyClasses, isArabic);
                }).toList(),
              ),
      ),
    );
  }

  Widget _buildDayList(List<ScheduleItem> classes, bool isArabic) {
    if (classes.isEmpty) {
      return Center(
        child: Text(
          isArabic ? "لا يوجد محاضرات هذا اليوم" : "No classes today",
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: classes.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = classes[index];
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              // FIX: Replaced deprecated withOpacity with withValues
              color: Colors.indigo.withValues(alpha: 0.2),
            ),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.school_outlined, color: Colors.indigo),
                Text(
                  item.time.split(' ')[0], // Shows just the number part
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            title: Text(
              item.subject,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(item.room),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.indigo[50],
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                item.time.contains("AM") ? "LEC" : "SEC", // Example Logic
                style: TextStyle(
                    color: Colors.indigo[900],
                    fontSize: 10,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(bool isArabic) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_month, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 10),
          Text(isArabic ? "سجل دخول أولاً" : "Please login first"),
        ],
      ),
    );
  }
}