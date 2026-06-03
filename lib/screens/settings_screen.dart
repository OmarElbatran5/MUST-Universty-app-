import 'package:flutter/material.dart';
import 'package:uni/models/app_state.dart';
import 'package:uni/models/user_data.dart'; // Ensure this matches your project structure

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _timetableNotifications = true;

  // Function to show the Update Info Dialog
  void _showUpdateInfoDialog() {
    final user = UserData.currentUser;
    if (user == null) return;

    // Initialize controllers with current data
    TextEditingController emailController =
        TextEditingController(text: user.email);
    // Controller for the phone number
    TextEditingController phoneController =
        TextEditingController(text: user.number);

    bool isArabic = AppState.localeNotifier.value.languageCode == 'ar';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(isArabic ? "تغيير البيانات" : "Update Information"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Email Field
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: isArabic ? "البريد الإلكتروني" : "Email",
                prefixIcon: const Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 15),
            // Phone Number Field
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: isArabic ? "رقم الهاتف" : "Phone Number",
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isArabic ? "إلغاء" : "Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                // Update the currentUser in memory
                UserData.currentUser = UserData(
                  name: user.name,
                  id: user.id, // ID remains unchanged
                  cgpa: user.cgpa,
                  status: user.status,
                  creditHours: user.creditHours,
                  rank: user.rank,
                  currentSemester: user.currentSemester,
                  profileImage: user.profileImage,
                  email: emailController.text,
                  number: phoneController.text, // New phone number
                  password: user.password,
                  // FIX: We must pass the existing schedule to the new UserData instance
                  schedule: user.schedule,
                );
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isArabic
                        ? "تم التحديث بنجاح"
                        : "Information Updated Successfully",
                  ),
                ),
              );
            },
            child: Text(isArabic ? "حفظ" : "Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isArabic = AppState.localeNotifier.value.languageCode == 'ar';
    bool isDark = AppState.themeNotifier.value == ThemeMode.dark;
    final user = UserData.currentUser;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(isArabic ? "الإعدادات" : "Settings"),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- PERSONAL INFORMATION SECTION ---
          _buildSectionHeader(
              isArabic ? "معلومات الحساب" : "Account Information"),
          _buildSettingsCard([
            _settingsTile(
              Icons.person_outline,
              isArabic ? "تحديث البيانات" : "Update Information",
              // Showing Email and Phone number in the subtitle
              "${user?.email ?? 'N/A'} | ${user?.number ?? 'N/A'}",
              onTap: _showUpdateInfoDialog,
            ),
          ]),

          const SizedBox(height: 25),

          // --- NOTIFICATIONS SECTION ---
          _buildSectionHeader(isArabic ? "التنبيهات" : "Notifications"),
          _buildSettingsCard([
            _settingsTile(
              Icons.notifications_active_outlined,
              isArabic ? "تنبيهات الجدول الدراسي" : "Timetable Notifications",
              isArabic ? "تذكير قبل المحاضرة" : "Reminders before class",
              trailing: Switch(
                value: _timetableNotifications,
                onChanged: (val) {
                  setState(() {
                    _timetableNotifications = val;
                  });
                },
                activeThumbColor: Colors.indigo,
              ),
            ),
          ]),

          const SizedBox(height: 25),

          // --- PREFERENCES SECTION ---
          _buildSectionHeader(isArabic ? "التفضيلات" : "Preferences"),
          _buildSettingsCard([
            _settingsTile(
              Icons.dark_mode_outlined,
              isArabic ? "الوضع الليلي" : "Dark Mode",
              null,
              trailing: Switch(
                value: isDark,
                onChanged: (val) {
                  AppState.themeNotifier.value =
                      val ? ThemeMode.dark : ThemeMode.light;
                  setState(() {});
                },
                activeThumbColor: Colors.indigo,
              ),
            ),
            _settingsTile(
              Icons.language_rounded,
              isArabic ? "لغة التطبيق" : "App Language",
              isArabic ? "العربية" : "English",
              onTap: () {
                AppState.localeNotifier.value =
                    isArabic ? const Locale('en') : const Locale('ar');
                setState(() {});
              },
            ),
          ]),

          const SizedBox(height: 40),

          // --- LOGOUT BUTTON ---
          _buildLogoutButton(context, isArabic),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            // FIX: Replaced deprecated withOpacity with withValues
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _settingsTile(IconData icon, String title, String? subtitle,
      {Widget? trailing, VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, color: Colors.indigo[400]),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      subtitle: subtitle != null
          ? Text(subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 13))
          : null,
      trailing: trailing ??
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildLogoutButton(BuildContext context, bool isArabic) {
    return OutlinedButton.icon(
      onPressed: () =>
          Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false),
      icon: const Icon(Icons.logout_rounded),
      label: Text(isArabic ? "تسجيل الخروج" : "Sign Out"),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.red,
        side: const BorderSide(color: Colors.red),
        padding: const EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}