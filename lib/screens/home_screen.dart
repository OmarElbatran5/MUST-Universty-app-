import 'package:flutter/material.dart';
import 'package:uni/models/app_state.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/user_data.dart';
import 'profile_screen.dart';
import 'services_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  Future<void> _contactSupport() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'omarelbatrant@gmail.com',
      queryParameters: {
        'subject': 'Support Request - MUST App',
      },
    );

    if (!await launchUrl(emailLaunchUri)) {
      // Guard the use of BuildContext across an async gap
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open email app")),
      );
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (index == 1) {
      Navigator.push(context,
          MaterialPageRoute(builder: (context) => const ProfileScreen()));
    } else if (index == 2) {
      Navigator.push(context,
          MaterialPageRoute(builder: (context) => const ServicesScreen()));
    } else if (index == 3) {
      _contactSupport();
    } else if (index == 4) {
      Navigator.push(context,
          MaterialPageRoute(builder: (context) => const SettingsScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isArabic = AppState.localeNotifier.value.languageCode == 'ar';
    final user = UserData.currentUser;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildDynamicHeader(user)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _sectionHeader(isArabic
                    ? "أخبار وفعاليات الجامعة"
                    : "University News & Events"),
                _buildHorizontalNews(),
                const SizedBox(height: 30),
                _sectionHeader(isArabic ? "أحدث العروض" : "Latest Offers"),
                _buildOfferCard(
                  isArabic ? "خصم 50%" : "50% Discount",
                  isArabic ? "مطعم الجامعة" : "University Food Court",
                  Icons.fastfood,
                  Colors.orange,
                ),
                _buildOfferCard(
                  isArabic ? "ورشة عمل مجانية" : "Free Workshop",
                  isArabic
                      ? "ندوة الحوسبة السحابية"
                      : "Cloud Computing Seminar",
                  Icons.biotech,
                  Colors.blue,
                ),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Theme.of(context).cardColor,
        selectedItemColor: Colors.indigo[400],
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: [
          BottomNavigationBarItem(
              icon: const Icon(Icons.home_rounded),
              label: isArabic ? "الرئيسية" : "Home"),
          BottomNavigationBarItem(
              icon: const Icon(Icons.person_rounded),
              label: isArabic ? "بروفايل" : "Profile"),
          BottomNavigationBarItem(
              icon: const Icon(Icons.grid_view_rounded),
              label: isArabic ? "خدمات" : "Service"),
          BottomNavigationBarItem(
              icon: const Icon(Icons.contact_support_rounded),
              label: isArabic ? "تواصل" : "Contact"),
          BottomNavigationBarItem(
              icon: const Icon(Icons.settings_rounded),
              label: isArabic ? "إعدادات" : "Settings"),
        ],
      ),
    );
  }

  Widget _buildDynamicHeader(UserData? user) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
      decoration: BoxDecoration(
        color: Colors.indigo[900],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(35),
          bottomRight: Radius.circular(35),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: CircleAvatar(
                  radius: 35,
                  backgroundImage:
                      AssetImage(user?.profileImage ?? "assets/profile1.png"),
                ),
              ),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.name ?? "Student Name",
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "ID: ${user?.id ?? "0000"} • ${user?.status ?? "Active"}",
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
              const Spacer(),
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none_rounded,
                        color: Colors.white, size: 30),
                    onPressed: () {
                      // Handle notifications click
                    },
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 8,
                        minHeight: 8,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 25),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              // Fixed deprecation: withOpacity -> withValues
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _infoStat("CGPA", user?.cgpa ?? "0.0"),
                    _infoStat("Rank", user?.rank ?? "N/A"),
                    _infoStat("Credit/Hrs", user?.creditHours ?? "0/0"),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 15),
                  child: Divider(color: Colors.white24, height: 1),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.auto_awesome,
                        color: Colors.amber, size: 18),
                    const SizedBox(width: 10),
                    Text(
                      "Current Term: ${user?.currentSemester ?? "N/A"}",
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoStat(String label, String value) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16)),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(color: Colors.white60, fontSize: 11)),
      ],
    );
  }

  Widget _sectionHeader(String title) {
    return Text(title,
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold));
  }

  Widget _buildHorizontalNews() {
    return SizedBox(
      height: 150,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(top: 15),
        children: [
          _newsItem("Graduation Expo", "Register now for the main hall event.",
              Colors.indigo[400]!),
          _newsItem("Library 24/7", "Exam season access is now active.",
              Colors.deepPurple[400]!),
        ],
      ),
    );
  }

  Widget _newsItem(String title, String sub, Color color) {
    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.notifications_active, color: Colors.white, size: 24),
          const Spacer(),
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16)),
          Text(sub,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildOfferCard(
      String title, String desc, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: CircleAvatar(
          // Fixed deprecation: withOpacity -> withValues
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(desc,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
        trailing:
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      ),
    );
  }
}