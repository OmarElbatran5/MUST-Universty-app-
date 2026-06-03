import 'package:flutter/material.dart';
import 'package:uni/models/app_state.dart';

class TransportScreen extends StatelessWidget {
  const TransportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder ensures the UI updates if the user toggles theme/language while on this screen
    return ValueListenableBuilder(
      valueListenable: AppState.themeNotifier,
      builder: (context, ThemeMode currentTheme, _) {
        bool isArabic = AppState.localeNotifier.value.languageCode == 'ar';
        bool isDark = currentTheme == ThemeMode.dark;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: Column(
            children: [
              _buildHeader(context, isArabic),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  children: [
                    _buildRouteCard(
                      context,
                      isArabic ? "6 أكتوبر" : "6th of October",
                      isArabic
                          ? "المحور - الحصري - نادي الصيد"
                          : "Mehaywar - Hosary - Shooting Club",
                      "07:30 AM",
                      Icons.location_city,
                      Colors.blue,
                      isDark,
                    ),
                    _buildRouteCard(
                      context,
                      isArabic ? "الهرم و فيصل" : "Haram & Faisal",
                      isArabic
                          ? "رماية - مشعل - نصر الدين"
                          : "Remaya - Meshal - Nasr El Din",
                      "07:15 AM",
                      Icons.directions_bus,
                      Colors.orange,
                      isDark,
                    ),
                    _buildRouteCard(
                      context,
                      isArabic ? "المهندسين" : "Mohandessin",
                      isArabic
                          ? "ميدان لبنان - جامعة الدول"
                          : "Lebanon Sq - Gameat El Dowal",
                      "07:45 AM",
                      Icons.map,
                      Colors.teal,
                      isDark,
                    ),
                    _buildRouteCard(
                      context,
                      isArabic ? "التجمع الخامس" : "New Cairo",
                      isArabic ? "الدائري - كايرو فيستيفال" : "Ring Road - CFC",
                      "07:00 AM",
                      Icons.explore,
                      Colors.purple,
                      isDark,
                    ),
                    const SizedBox(height: 20),
                    _buildSupportInfo(isArabic, isDark),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, bool isArabic) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 10,
        left: 20,
        right: 20,
        bottom: 30,
      ),
      decoration: BoxDecoration(
        color: Colors.indigo[900],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? "مواعيد الحافلات" : "Bus Schedule",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isArabic
                      ? "تحرك جميع الحافلات في المواعيد المحددة بدقة"
                      : "Buses depart strictly at the designated times.",
                  style: TextStyle(
                    // FIX: .withValues() instead of .withOpacity()
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteCard(BuildContext context, String title, String stations,
      String time, IconData icon, Color color, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF252525) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            // FIX: .withValues() instead of .withOpacity()
            color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.06),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            // Logic for showing specific bus location
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    // FIX: .withValues() instead of .withOpacity()
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(icon, color: color, size: 26),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          color: isDark ? Colors.white : Colors.indigo[900],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        stations,
                        style: TextStyle(
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isDark
                            // FIX: .withValues() instead of .withOpacity()
                            ? Colors.indigo[900]!.withValues(alpha: 0.4)
                            : Colors.indigo[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        time,
                        style: TextStyle(
                          color: isDark ? Colors.indigo[100] : Colors.indigo[900],
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Icon(
                      Icons.chevron_right,
                      color: isDark ? Colors.grey[700] : Colors.grey[300],
                    )
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSupportInfo(bool isArabic, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        // FIX: .withValues() instead of .withOpacity()
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white10 : Colors.transparent),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.indigo[400], size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isArabic
                  ? "لأية شكاوى أو اقتراحات، يرجى الاتصال بمكتب النقل."
                  : "For complaints or suggestions, please contact the transport office.",
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey[400] : Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }
}