import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:uni/models/app_state.dart';

class BuildingRecognitionScreen extends StatefulWidget {
  const BuildingRecognitionScreen({super.key});

  @override
  State<BuildingRecognitionScreen> createState() =>
      _BuildingRecognitionScreenState();
}

class _BuildingRecognitionScreenState
    extends State<BuildingRecognitionScreen> {
  final ImagePicker _picker = ImagePicker();

  bool    _isLoading    = false;
  String? _buildingName;
  bool    _hasResult    = false;
  bool    _isError      = false;

  final String _apiUrl = 'https://hasooooonnn-api.hf.space/search';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scanBuilding());
  }

  Future<void> _scanBuilding() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (!mounted) return;
    if (photo == null) {
      if (!_hasResult) Navigator.pop(context);
      return;
    }

    setState(() {
      _isLoading    = true;
      _hasResult    = false;
      _buildingName = null;
      _isError      = false;
    });

    try {
      final request = http.MultipartRequest('POST', Uri.parse(_apiUrl));
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          photo.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );

      final streamed  = await request.send().timeout(const Duration(seconds: 30));
      final response  = await http.Response.fromStream(streamed);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data            = json.decode(response.body) as Map<String, dynamic>;
        final bool success    = data['success'] == true;
        final bool matchFound = data['match_found'] == true;

        setState(() {
          _hasResult    = true;
          _buildingName = (success && matchFound)
              ? data['building_name']?.toString()
              : null;
        });
      } else {
        setState(() { _hasResult = true; _isError = true; });
      }
    } on Exception {
      if (!mounted) return;
      setState(() { _hasResult = true; _isError = true; });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isArabic = AppState.localeNotifier.value.languageCode == 'ar';
    final bool isDark   = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F0F0F) : const Color(0xFFF0F2F8),
      appBar: AppBar(
        title: Text(isArabic ? 'ماسح المباني' : 'Building Scanner'),
        centerTitle: true,
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: _isLoading
              ? _buildLoading(isArabic)
              : _hasResult
                  ? _buildResult(isArabic, isDark)
                  : const SizedBox.shrink(),
        ),
      ),
      floatingActionButton: (!_isLoading && _hasResult)
          ? FloatingActionButton.extended(
              onPressed: _scanBuilding,
              backgroundColor: const Color(0xFF1A237E),
              icon: const Icon(Icons.camera_alt_rounded, color: Colors.white),
              label: Text(
                isArabic ? 'مسح مجدداً' : 'Scan Again',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600),
              ),
            )
          : null,
    );
  }

  // ── Loading ──────────────────────────────
  Widget _buildLoading(bool isArabic) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 90, height: 90,
          decoration: BoxDecoration(
            // ✅ Fix 1 (Ln 136): withOpacity → withValues
            color: const Color(0xFF1A237E).withValues(alpha: 0.08),
            shape: BoxShape.circle,
          ),
          child: const Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(
              color: Color(0xFF1A237E),
              strokeWidth: 3,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          isArabic ? 'جاري تحليل المبنى...' : 'Analyzing Building...',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A237E),
          ),
        ),
      ],
    );
  }

  // ── Result: detected OR not found OR error ──
  Widget _buildResult(bool isArabic, bool isDark) {
    if (_isError) {
      return _resultCard(
        isDark: isDark,
        icon: Icons.wifi_off_rounded,
        iconColor: Colors.red,
        title: isArabic ? 'تعذّر الاتصال' : 'Connection Failed',
        subtitle: isArabic
            ? 'تحقق من اتصالك بالإنترنت وحاول مجدداً.'
            : 'Check your internet connection and try again.',
      );
    }

    if (_buildingName != null && _buildingName!.isNotEmpty) {
      return _resultCard(
        isDark: isDark,
        icon: Icons.location_city_rounded,
        iconColor: const Color(0xFF1A237E),
        title: _buildingName!,
        subtitle: isArabic ? 'تم التعرف على المبنى' : 'Building identified',
        isSuccess: true,
      );
    }

    return _resultCard(
      isDark: isDark,
      icon: Icons.search_off_rounded,
      iconColor: Colors.orange,
      title: isArabic ? 'لم يتم التعرف على المبنى' : 'No Building Detected',
      subtitle: isArabic
          ? 'جرّب زاوية أوضح أو اقترب من المبنى.'
          : 'Try a clearer angle or move closer.',
    );
  }

  Widget _resultCard({
    required bool isDark,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    bool isSuccess = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            // ✅ Fix 2 (Ln 215): withOpacity → withValues
            color: iconColor.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          // ✅ Fix 3 (Ln 221): withOpacity → withValues
          color: iconColor.withValues(alpha: 0.18),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              // ✅ Fix 4 (Ln 232): withOpacity → withValues
              color: iconColor.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 40),
          ),
          const SizedBox(height: 24),

          Text(
            title,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isSuccess
                  ? (isDark ? Colors.white : const Color(0xFF1A237E))
                  : iconColor,
              height: 1.3,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),

          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}