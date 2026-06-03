import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uni/models/app_state.dart';

class OutdoorMapScreen extends StatefulWidget {
  const OutdoorMapScreen({super.key});

  @override
  State<OutdoorMapScreen> createState() => _OutdoorMapScreenState();
}

class _OutdoorMapScreenState extends State<OutdoorMapScreen> {
  Future<void> _launchMaps(double lat, double lng, String label) async {
    // Note: Ensure your URL logic is correct for production
    final String googleMapsUrl = "https://www.google.com/maps/search/?api=1&query=$lat,$lng";
    final Uri url = Uri.parse(googleMapsUrl);

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      // FIX: Guard BuildContext usage across async gap
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Could not navigate to $label")),
        );
      }
    }
  }

  void _showBuildingsOptions(bool isArabic, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      // FIX: withValues replaces withOpacity
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark
                  // FIX: withValues replaces withOpacity
                  ? Colors.grey[900]!.withValues(alpha: 0.95)
                  : Colors.white.withValues(alpha: 0.9),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(35)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[700] : Colors.grey[400],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  isArabic ? "اختر المبنى" : "Select Building",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.indigo[200] : Colors.indigo,
                  ),
                ),
                const SizedBox(height: 20),
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    _modernGridTile(isArabic ? "شئون الطلاب" : "SS",
                        Icons.school, 29.99549, 30.96673, isDark),
                    _modernGridTile(isArabic ? "الصيدلة" : "PH", Icons.science,
                        29.99654, 30.96641, isDark),
                    _modernGridTile(isArabic ? "الحاسبات" : "MC",
                        Icons.computer, 29.99574, 30.96542, isDark),
                    _modernGridTile(isArabic ? "الإدارة" : "Business",
                        Icons.work, 29.99478, 30.96702, isDark),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _modernGridTile(
      String title, IconData icon, double lat, double lng, bool isDark) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        _launchMaps(lat, lng, title);
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark
              // FIX: withValues replaces withOpacity
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.indigo.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isDark 
                  ? Colors.white10 
                  // FIX: withValues replaces withOpacity
                  : Colors.indigo.withValues(alpha: 0.1)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color: isDark ? Colors.indigo[200] : Colors.indigo, size: 28),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isArabic = AppState.localeNotifier.value.languageCode == 'ar';
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                "assets/MUST.png",
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      isDark
                          // FIX: withValues replaces withOpacity
                          ? Colors.black.withValues(alpha: 0.7)
                          : Colors.black.withValues(alpha: 0.4),
                      Colors.transparent,
                      isDark
                          // FIX: withValues replaces withOpacity
                          ? Colors.black.withValues(alpha: 0.8)
                          : Colors.black.withValues(alpha: 0.5),
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _glassCircleBtn(
                            Icons.arrow_back,
                            () => Navigator.pop(context),
                          ),
                          _glassCircleBtn(Icons.notifications_none, () {}),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                    Text(
                      isArabic ? "أهلاً بك، أيها الطالب!" : "Hello, Student!",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      isArabic
                          ? "إلى أين تريد الذهاب اليوم؟"
                          : "Where are you heading today?",
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 30,
              left: 10,
              right: 10,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(35),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: 20, horizontal: 5),
                    decoration: BoxDecoration(
                      color: isDark
                          // FIX: withValues replaces withOpacity
                          ? Colors.black.withValues(alpha: 0.4)
                          : Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(35),
                      // FIX: withValues replaces withOpacity
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _modernNavBtn(
                          isArabic ? "الأوبرا" : "Opera",
                          Icons.theater_comedy_outlined,
                          () => _launchMaps(29.9718, 30.9445, "Opera"),
                        ),
                        _modernNavBtn(
                          isArabic ? "المكتبة" : "Library",
                          Icons.local_library_outlined,
                          () => _launchMaps(29.995651, 30.963544, "Library"),
                        ),
                        _modernNavBtn(
                          isArabic ? "الجيم" : "Bulls",
                          Icons.fitness_center_rounded,
                          () =>
                              _launchMaps(29.994354, 30.966521, "Bulls Sports"),
                        ),
                        _modernNavBtn(
                          isArabic ? "المطاعم" : "Food Court",
                          Icons.fastfood_outlined,
                          () => _launchMaps(29.995258, 30.965315, "Food Court"),
                        ),
                        _modernNavBtn(
                          isArabic ? "المباني" : "Buildings",
                          Icons.apartment_rounded,
                          () => _showBuildingsOptions(isArabic, isDark),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glassCircleBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(50),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              // FIX: withValues replaces withOpacity
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              // FIX: withValues replaces withOpacity
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ),
      ),
    );
  }

  Widget _modernNavBtn(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.indigo.shade400, Colors.indigo.shade700],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  // FIX: withValues replaces withOpacity
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                )
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}