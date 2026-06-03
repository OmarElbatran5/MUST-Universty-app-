import 'package:flutter/material.dart';
import 'package:uni/models/app_state.dart';
import 'package:uni/models/user_data.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<UserData> _filteredUsers = [];

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    await UserData.init();
    if (!mounted) return; // FIX: Prevents setState after dispose
    _runFilter(_searchCtrl.text);
  }

  void _runFilter(String query) {
    List<UserData> results = [];
    if (query.isEmpty) {
      results = UserData.allUsers;
    } else {
      results = UserData.allUsers
          .where((user) =>
              user.name.toLowerCase().contains(query.toLowerCase()) ||
              user.id.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }

    if (mounted) {
      setState(() {
        _filteredUsers = results;
      });
    }
  }

  void _showStudentDetails(BuildContext context, UserData user) {
    bool isArabic = AppState.localeNotifier.value.languageCode == 'ar';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10))),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundImage: user.profileImage.isNotEmpty
                        ? AssetImage(user.profileImage)
                        : null,
                    child: user.profileImage.isEmpty
                        ? const Icon(Icons.person, size: 35)
                        : null,
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name,
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                        Text("ID: ${user.id}",
                            style: TextStyle(
                                color: Colors.red[900],
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_note,
                        color: Colors.blue, size: 30),
                    onPressed: () {
                      Navigator.pop(context);
                      _showEditDialog(context, user);
                    },
                  )
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _detailItem(Icons.email,
                      isArabic ? "البريد الإلكتروني" : "Email", user.email),
                  _detailItem(Icons.phone, isArabic ? "رقم الهاتف" : "Phone",
                      user.number),
                  _detailItem(Icons.grade, isArabic ? "المعدل التراكمي" : "GPA",
                      user.cgpa),
                  _detailItem(Icons.lock_open,
                      isArabic ? "كلمة المرور" : "Password", user.password),
                  _detailItem(
                      Icons.school,
                      isArabic ? "المستوى الدراسي" : "Level",
                      user.currentSemester),
                  _detailItem(
                      Icons.timer,
                      isArabic ? "الساعات المعتمدة" : "Credit Hours",
                      user.creditHours),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                // FIX: Updated from .withOpacity to .withValues
                color: Colors.red[50]!.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: Colors.red[900], size: 20),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, UserData user) {
    final nameCtrl = TextEditingController(text: user.name);
    final idCtrl = TextEditingController(text: user.id);
    final emailCtrl = TextEditingController(text: user.email);
    final phoneCtrl = TextEditingController(text: user.number);
    final passCtrl = TextEditingController(text: user.password);
    final gpaCtrl = TextEditingController(text: user.cgpa);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Edit: ${user.name}",
            style:
                TextStyle(color: Colors.red[900], fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: MediaQuery.of(context).size.width * 0.9,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildField(nameCtrl, "Full Name", Icons.person),
                _buildField(idCtrl, "Student ID", Icons.badge),
                _buildField(emailCtrl, "Email", Icons.email),
                _buildField(phoneCtrl, "Phone", Icons.phone),
                _buildField(passCtrl, "Password", Icons.lock),
                _buildField(gpaCtrl, "GPA", Icons.grade),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[900],
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            onPressed: () async {
              await UserData.updateUser(
                originalId: user.id,
                newName: nameCtrl.text,
                newId: idCtrl.text,
                newGpa: gpaCtrl.text,
                newEmail: emailCtrl.text,
                newNumber: phoneCtrl.text,
                newPass: passCtrl.text,
                newStatus: user.status,
                newCredit: user.creditHours,
                newRank: user.rank,
                newSemester: user.currentSemester,
                newRole: user.role,
                newImage: user.profileImage,
              );
              _refreshData();
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text("Save", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildField(
      TextEditingController controller, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, size: 18, color: Colors.red[900]),
          labelText: label,
          labelStyle: const TextStyle(fontSize: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          isDense: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isArabic = AppState.localeNotifier.value.languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? "إدارة الطلاب" : "Student Management"),
        backgroundColor: Colors.red[900],
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (value) => _runFilter(value),
              decoration: InputDecoration(
                hintText: isArabic
                    ? "بحث بالاسم أو الكود..."
                    : "Search by name or ID...",
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                fillColor: Colors.white,
                filled: true,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
      ),
      body: _filteredUsers.isEmpty
          ? Center(
              child: Text(isArabic ? "لا يوجد نتائج" : "No students found"))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemCount: _filteredUsers.length,
              itemBuilder: (context, index) {
                final user = _filteredUsers[index];
                if (user.id == "ADMIN1") return const SizedBox.shrink();

                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                  child: ListTile(
                    onTap: () => _showStudentDetails(context, user),
                    leading: CircleAvatar(
                      radius: 20,
                      backgroundImage: user.profileImage.isNotEmpty
                          ? AssetImage(user.profileImage)
                          : null,
                      child: user.profileImage.isEmpty
                          ? const Icon(Icons.person, size: 20)
                          : null,
                    ),
                    title: Text(user.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text("ID: ${user.id}",
                        style: const TextStyle(fontSize: 12)),
                    trailing: const Icon(Icons.arrow_forward_ios,
                        size: 14, color: Colors.grey),
                  ),
                );
              },
            ),
    );
  }
}