import 'package:flutter/material.dart';
import '../models/user_data.dart';
import 'package:uni/models/app_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Check global state for language and theme
    bool isArabic = AppState.localeNotifier.value.languageCode == 'ar';

    // Get the instance of the currently logged-in user
    final user = UserData.currentUser;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(isArabic ? "ملف الطالب" : "Student Profile"),
        backgroundColor: Colors.indigo[900],
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildProfileHeader(isArabic, user),
            const SizedBox(height: 25),
            _buildStatsSection(context, isArabic, user),
            const SizedBox(height: 25),
            _buildInfoSection(context, isArabic, user),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(bool isArabic, UserData? user) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.indigo[900],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      padding: const EdgeInsets.only(bottom: 40, top: 10),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                ),
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.white,
                  backgroundImage:
                      AssetImage(user?.profileImage ?? "assets/profile1.png"),
                ),
              ),
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.amber,
                child: IconButton(
                  icon: const Icon(Icons.camera_alt,
                      size: 18, color: Colors.white),
                  onPressed: () {
                    // Logic to change profile picture
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            user?.name ?? "N/A",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            isArabic
                ? "رقم القيد: ${user?.id ?? ""} | علوم الحاسب"
                : "ID: ${user?.id ?? ""} | Computer Science",
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(
      BuildContext context, bool isArabic, UserData? user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _statItem(context, isArabic ? "المعدل" : "GPA", user?.cgpa ?? "0.0"),
          _statItem(
              context, isArabic ? "الترتيب" : "Rank", user?.rank ?? "N/A"),
          _statItem(context, isArabic ? "الساعات" : "Credits",
              (user?.creditHours ?? "0 / 0").split(' ')[0]),
        ],
      ),
    );
  }

  Widget _statItem(BuildContext context, String label, String value) {
    return Container(
      width: 105,
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.indigoAccent,
            ),
          ),
          Text(label,
              style:
                  TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildInfoSection(
      BuildContext context, bool isArabic, UserData? user) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
          )
        ],
      ),
      child: Column(
        children: [
          _infoTile(
              context,
              Icons.email_outlined,
              isArabic ? "البريد الرسمي" : "Official Email",
              "${user?.email ?? "0000"}@university.edu"),
          const Divider(height: 1, indent: 20, endIndent: 20),
          _infoTile(context, Icons.info_outline, isArabic ? "الحالة" : "Status",
              user?.status ?? "Active"),
          const Divider(height: 1, indent: 20, endIndent: 20),
          _infoTile(
              context,
              Icons.calendar_today_outlined,
              isArabic ? "الفصل الحالي" : "Current Term",
              user?.currentSemester ?? "N/A"),
          const Divider(height: 1, indent: 20, endIndent: 20),
          _infoTile(
            context,
            Icons.location_on_outlined,
            isArabic ? "المقر" : "Campus",
            isArabic ? "المبنى الرئيسي - الجيزة" : "Main Building - Giza",
          ),
        ],
      ),
    );
  }

  Widget _infoTile(
      BuildContext context, IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.indigo.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.indigo[400], size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
      ),
    );
  }
}