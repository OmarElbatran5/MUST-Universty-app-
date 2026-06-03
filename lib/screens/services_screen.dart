import 'package:flutter/material.dart';
import 'package:uni/models/app_state.dart';
import 'package:uni/models/user_data.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:uni/features/transport.dart';
import 'package:uni/features/library.dart';
import 'package:uni/features/building_recognition.dart';
import 'package:uni/features/schedule.dart';
import 'package:uni/features/admin/admin_panel.dart';
import 'package:uni/features/outdoor_map.dart';
import 'package:uni/features/indoor_map.dart'; // Ensure this path is correct
import 'package:uni/features/chat/chat_screen.dart'; // Imported chat_screen.dart

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isArabic = AppState.localeNotifier.value.languageCode == 'ar';
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool isAdmin = UserData.currentUser?.isAdmin ?? false;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(isArabic),
          _buildHeader(isArabic, isDark),
          if (isAdmin)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: _buildAdminBar(context, isArabic),
              ),
            ),
          _buildServicesGrid(context, isArabic, isDark),
        ],
      ),
    );
  }

  // ================= APP BAR =================
  Widget _buildAppBar(bool isArabic) {
    return SliverAppBar(
      expandedHeight: 140,
      pinned: true,
      backgroundColor: Colors.indigo[900],
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: Text(
          isArabic ? "مركز الجامعة" : "University Hub",
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/MUST.png', fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black38,
                    Colors.indigo[900]!.withValues(alpha: 0.7)
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= HEADER =================
  Widget _buildHeader(bool isArabic, bool isDark) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(25, 30, 25, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isArabic ? "الخدمات المتاحة" : "Available Services",
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.indigo[200] : const Color(0xFF1A237E),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isArabic
                  ? "اختر قسماً للمتابعة"
                  : "Select a department to continue",
              style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                  fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // ================= ADMIN BAR =================
  Widget _buildAdminBar(BuildContext context, bool isArabic) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AdminPanel()),
      ),
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.red.shade900, Colors.red.shade700],
          ),
          borderRadius: BorderRadius.circular(15),
         ),
        child: Row(
          children: [
            const Icon(Icons.admin_panel_settings, color: Colors.white),
            const SizedBox(width: 15),
            Text(
              isArabic ? "لوحة التحكم بالإدارة" : "Administrative Control",
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }

  // ================= GRID =================
  Widget _buildServicesGrid(BuildContext context, bool isArabic, bool isDark) {
    final services = [
      _ServiceItem(
          title: isArabic ? "المساعد الذكي" : "AI Assistant",
          sub: isArabic ? "دردشة فورية" : "Instant Chat",
          icon: Icons.forum_rounded,
          color: Colors.amber,
          action: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const ChatScreen()))), // Linked to ChatScreen
      _ServiceItem(
          title: isArabic ? "التعلم الإلكتروني" : "E-Learning",
          sub: isArabic ? "المنصة والدرجات" : "LMS & Grades",
          icon: Icons.auto_stories,
          color: Colors.blue,
          action: () => _launchURL("https://smartlearning.must.edu.eg/")),
      _ServiceItem(
          title: isArabic ? "الجدول الدراسي" : "Schedule",
          sub: isArabic ? "المواعيد والقاعات" : "Classes & Halls",
          icon: Icons.calendar_today,
          color: Colors.teal,
          action: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const ScheduleScreen()))),
      _ServiceItem(
          title: isArabic ? "تمييز المباني" : "Building Scan",
          sub: isArabic ? "الذكاء الاصطناعي" : "AI Recognition",
          icon: Icons.camera_enhance,
          color: Colors.deepOrange,
          action: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const BuildingRecognitionScreen()))),
      _ServiceItem(
          title: isArabic ? "المكتبة" : "Library",
          sub: isArabic ? "المصادر الرقمية" : "E-Resources",
          icon: Icons.local_library,
          color: Colors.purple,
          action: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const LibraryScreen()))),
      _ServiceItem(
          title: isArabic ? "المواصلات" : "Transport",
          sub: isArabic ? "مسارات الحافلات" : "Bus Routes",
          icon: Icons.directions_bus,
          color: Colors.cyan,
          action: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const TransportScreen()))),
      _ServiceItem(
          title: isArabic ? "الخريطة الخارجية" : "Outdoor Map",
          sub: isArabic ? "خريطة الحرم الجامعي" : "Campus Navigation",
          icon: Icons.map,
          color: Colors.green,
          action: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const OutdoorMapScreen()))),
      // --- NEW INDOOR MAP BUTTON ---
      _ServiceItem(
          title: isArabic ? "خريطة داخلية" : "Indoor Map",
          sub: isArabic ? "داخل المباني" : "Inside Buildings",
          icon: Icons.layers_rounded,
          color: Colors.indigo,
          action: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const IndoorMapScreen()))),
    ];

    return SliverPadding(
      padding: const EdgeInsets.all(20),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 15,
          crossAxisSpacing: 15,
          childAspectRatio: 1.1,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => _serviceCard(context, services[index], isDark),
          childCount: services.length,
        ),
      ),
    );
  }

  // ================= CARD =================
  Widget _serviceCard(BuildContext context, _ServiceItem item, bool isDark) {
    return InkWell(
      onTap: item.action,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isDark ? Colors.grey[900] : Colors.white,
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black45 : Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.icon, color: item.color, size: 28),
            const SizedBox(height: 10),
            Text(
              item.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.sub,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: isDark ? Colors.white70 : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= MODEL =================
class _ServiceItem {
  final String title;
  final String sub;
  final IconData icon;
  final Color color;
  final VoidCallback action;

  _ServiceItem({
    required this.title,
    required this.sub,
    required this.icon,
    required this.color,
    required this.action,
  });
}