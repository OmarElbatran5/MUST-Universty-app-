import 'package:flutter/material.dart';
import 'package:uni/models/app_state.dart';
import 'package:url_launcher/url_launcher.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String selectedTrack = 'CS';
  String searchQuery = "";
  final TextEditingController _searchController = TextEditingController();

  // Faculty Data
  final List<Map<String, dynamic>> allTracks = [
    {
      'id': 'CS',
      'en': 'Computer Science',
      'ar': 'حاسبات',
      'icon': Icons.computer,
      'color': Colors.blue
    },
    {
      'id': 'Med',
      'en': 'Medicine',
      'ar': 'طب',
      'icon': Icons.medical_services,
      'color': Colors.red
    },
    {
      'id': 'Eng',
      'en': 'Engineering',
      'ar': 'هندسة',
      'icon': Icons.architecture,
      'color': Colors.orange
    },
    {
      'id': 'Bus',
      'en': 'Business',
      'ar': 'بيزنس',
      'icon': Icons.payments,
      'color': Colors.green
    },
  ];

  // Book Data
  final Map<String, List<Map<String, String>>> trackData = {
    'CS': [
      {'title': 'Introduction to Algorithms', 'author': 'Cormen et al.'},
      {'title': 'Clean Code', 'author': 'Robert C. Martin'},
      {'title': 'Operating System Concepts', 'author': 'Silberschatz'},
      {
        'title': 'Artificial Intelligence: A Modern Approach',
        'author': 'Russell & Norvig'
      },
      {'title': 'Design Patterns', 'author': 'Gang of Four'},
    ],
    'Med': [
      {'title': 'Gray\'s Anatomy', 'author': 'Henry Gray'},
      {
        'title': 'Harrison\'s Principles of Internal Medicine',
        'author': 'Jameson et al.'
      },
      {
        'title': 'Guyton and Hall Textbook of Medical Physiology',
        'author': 'John E. Hall'
      },
      {'title': 'Robbins Basic Pathology', 'author': 'Kumar et al.'},
      {'title': 'Rang & Dale\'s Pharmacology', 'author': 'Ritter et al.'},
    ],
    'Eng': [
      {'title': 'Vector Mechanics for Engineers', 'author': 'Beer & Johnston'},
      {'title': 'Thermodynamics: An Engineering Approach', 'author': 'Cengel'},
      {'title': 'Art of Electronics', 'author': 'Horowitz & Hill'},
      {'title': 'Civil Engineering Materials', 'author': 'Somayaji'},
      {'title': 'Machinery\'s Handbook', 'author': 'Oberg et al.'},
    ],
    'Bus': [
      {'title': 'Principles of Economics', 'author': 'N. Gregory Mankiw'},
      {'title': 'Financial Accounting', 'author': 'Weygandt'},
      {'title': 'Marketing Management', 'author': 'Philip Kotler'},
      {'title': 'The Intelligent Investor', 'author': 'Benjamin Graham'},
      {'title': 'Organizational Behavior', 'author': 'Stephen Robbins'},
    ],
  };

  // Function to launch the University Library website
  Future<void> _launchPortal() async {
    final Uri url = Uri.parse('https://library.must.edu.eg/index.html');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not launch library portal")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isArabic = AppState.localeNotifier.value.languageCode == 'ar';
    bool isDark = AppState.themeNotifier.value == ThemeMode.dark;

    final filteredTracks = allTracks.where((track) {
      final name = isArabic ? track['ar'] : track['en'];
      return name.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? "المكتبة الأكاديمية" : "Academic Library"),
        backgroundColor: Colors.purple[800],
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildHeader(isArabic, isDark),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(
                      isArabic ? "الكليات المتاحة" : "Available Faculties",
                      isDark),
                  _buildTrackList(isArabic, filteredTracks),
                  _buildSectionTitle(
                      isArabic ? "قائمة الكتب" : "Book List", isDark),
                  _buildBookList(isArabic, isDark),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isArabic, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(25, 10, 25, 25),
      decoration: BoxDecoration(
        color: Colors.purple[800],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          // University Library Website Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _launchPortal,
              icon: const Icon(Icons.language, size: 18),
              label: Text(
                isArabic ? "بوابة مكتبة جامعة MUST" : "MUST Library Portal",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.purple[800],
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 15),
          // Search Bar
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => searchQuery = value),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: isArabic ? "بحث عن كلية..." : "Search for a track...",
              // FIX: withValues replaces withOpacity
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
              prefixIcon: const Icon(Icons.search, color: Colors.white),
              filled: true,
              // FIX: withValues replaces withOpacity
              fillColor: Colors.white.withValues(alpha: 0.2),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.purple[200] : Colors.purple[900],
        ),
      ),
    );
  }

  Widget _buildTrackList(
      bool isArabic, List<Map<String, dynamic>> filteredTracks) {
    if (filteredTracks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20.0),
        child: Text(isArabic ? "لا توجد نتائج" : "No tracks found"),
      );
    }

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        itemCount: filteredTracks.length,
        itemBuilder: (context, index) {
          final track = filteredTracks[index];
          bool isSelected = selectedTrack == track['id'];
          return GestureDetector(
            onTap: () {
              if (trackData.containsKey(track['id'])) {
                setState(() => selectedTrack = track['id']);
              }
            },
            child: Container(
              width: 100,
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              decoration: BoxDecoration(
                color: isSelected
                    ? track['color']
                    // FIX: withValues replaces withOpacity
                    : (track['color'] as Color).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(track['icon'],
                      color: isSelected ? Colors.white : track['color']),
                  const SizedBox(height: 5),
                  Text(
                    isArabic ? track['ar'] : track['en'],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBookList(bool isArabic, bool isDark) {
    final currentBooks = trackData[selectedTrack] ?? [];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: currentBooks.length,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[900] : Colors.white,
            borderRadius: BorderRadius.circular(12),
            // FIX: withValues replaces withOpacity
            border: Border.all(color: Colors.purple.withValues(alpha: 0.1)),
          ),
          child: ListTile(
            leading: const Icon(Icons.book, color: Colors.purple),
            title: Text(
              currentBooks[index]['title']!,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            subtitle: Text(
              currentBooks[index]['author']!,
              style: const TextStyle(fontSize: 12),
            ),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("${currentBooks[index]['title']} selected"),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          ),
        );
      },
    );
  }
}