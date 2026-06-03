import 'dart:collection';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Indoor Navigation',
      debugShowCheckedModeBanner: false,
      // Supporting both light and dark themes using seed colors
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1A237E),
        brightness: Brightness.light,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF1A237E),
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system, // Dynamically responds to system preferences
      home: const IndoorMapScreen(),
    );
  }
}

class IndoorMapScreen extends StatefulWidget {
  const IndoorMapScreen({super.key});
  @override
  State<IndoorMapScreen> createState() => _IndoorMapScreenState();
}

class _IndoorMapScreenState extends State<IndoorMapScreen> {
  final TextEditingController _startController = TextEditingController();
  final TextEditingController _endController   = TextEditingController();

  bool         _isLoading    = false;
  List<String> _pathSteps    = [];
  String?      _errorMessage;

  final Map<String, Offset> _nodeCoords = {
    'ENTRANCE':     const Offset(0.05, 0.05),
    'TOILET_1':     const Offset(0.05, 0.11),
    'TOILET_2':     const Offset(0.05, 0.23),
    'ROOM_216A':    const Offset(0.23, 0.05),
    'ROOM_216B':    const Offset(0.41, 0.05),
    'ROOM_217A':    const Offset(0.59, 0.05),
    'ROOM_217B':    const Offset(0.77, 0.05),
    'CORNER_1':     const Offset(0.95, 0.05),
    'ROOM_219A':    const Offset(0.95, 0.19),
    'ROOM_219B':    const Offset(0.95, 0.33),
    'DR_OFFICE_1':  const Offset(0.95, 0.47),
    'ROOM_220':     const Offset(0.95, 0.61),
    'DR_OFFICE_2':  const Offset(0.95, 0.75),
    'ROOM_206':     const Offset(0.77, 0.95),
    'ROOM_207':     const Offset(0.59, 0.95),
    'ROOM_208':     const Offset(0.41, 0.95),
    'DEAN_OFFICE':  const Offset(0.23, 0.95),
    'ROOM_210':     const Offset(0.05, 0.95),
    'ROOM_211':     const Offset(0.05, 0.81),
    'ROOM_212':     const Offset(0.05, 0.67),
  };

  // Dual-language localizations dictionary mapping tokens to English and Arabic
  final Map<String, Map<String, String>> _localizedStrings = {
    'ENTRANCE':    {'en': 'Entrance', 'ar': 'المدخل'},
    'TOILET_1':    {'en': 'Toilet 1', 'ar': 'دورات المياه ١'},
    'TOILET_2':    {'en': 'Toilet 2', 'ar': 'دورات المياه ٢'},
    'ROOM_216A':   {'en': 'Room 216A', 'ar': 'قاعة ٢١٦ أ'},
    'ROOM_216B':   {'en': 'Room 216B', 'ar': 'قاعة ٢١٦ ب'},
    'ROOM_217A':   {'en': 'Room 217A', 'ar': 'قاعة ٢١٧ أ'},
    'ROOM_217B':   {'en': 'Room 217B', 'ar': 'قاعة ٢١٧ ب'},
    'CORNER_1':    {'en': 'Corner 1', 'ar': 'الممر الأول'},
    'ROOM_219A':   {'en': 'Room 219A', 'ar': 'قاعة ٢١٩ أ'},
    'ROOM_219B':   {'en': 'Room 219B', 'ar': 'قاعة ٢١٩ ب'},
    'DR_OFFICE_1': {'en': 'Dr Office 1', 'ar': 'مكتب دكتور ١'},
    'ROOM_220':    {'en': 'Room 220', 'ar': 'قاعة ٢٢٠'},
    'DR_OFFICE_2': {'en': 'Dr Office 2', 'ar': 'مكتب دكتور ٢'},
    'ROOM_206':    {'en': 'Room 206', 'ar': 'قاعة ٢٠٦'},
    'ROOM_207':    {'en': 'Room 207', 'ar': 'قاعة ٢٠٧'},
    'ROOM_208':    {'en': 'Room 208', 'ar': 'قاعة ٢٠٨'},
    'DEAN_OFFICE': {'en': 'Dean Office', 'ar': 'مكتب العميد'},
    'ROOM_210':    {'en': 'Room 210', 'ar': 'قاعة ٢١٠'},
    'ROOM_211':    {'en': 'Room 211', 'ar': 'قاعة ٢١١'},
    'ROOM_212':    {'en': 'Room 212', 'ar': 'قاعة ٢١٢'},
    'title':       {'en': 'Indoor Navigation', 'ar': 'الملاحة الداخلية'},
    'start_label': {'en': 'Start Room', 'ar': 'غرفة البداية'},
    'end_label':   {'en': 'Destination Room', 'ar': 'غرفة الوجهة'},
    'btn_find':    {'en': 'Find Path', 'ar': 'ابحث عن المسار'},
    'route_title': {'en': 'Route', 'ar': 'المسار المعين'},
    'err_empty':   {'en': 'Please enter both rooms.', 'ar': 'يرجى إدخال الغرفتين معاً.'},
    'err_unknown': {'en': 'Unknown room', 'ar': 'غرفة غير معروفة'},
    'err_valid':   {'en': 'Valid rooms:', 'ar': 'الغرف المتاحة:'},
    'err_no_path': {'en': 'No path found between', 'ar': 'لم يتم العثور على مسار بين'},
  };

  String _getTxt(String key, String lang) {
    if (_localizedStrings.containsKey(key)) {
      return _localizedStrings[key]![lang] ?? key;
    }
    return key;
  }

  // Reverse helper to safely interpret input parameters in either English or Arabic
  String? _findTokenFromInput(String input) {
    final cleanInput = input.trim().toLowerCase();
    if (cleanInput.isEmpty) return null;

    for (var entry in _localizedStrings.entries) {
      if (entry.key == 'title' || entry.key.startsWith('btn_') || entry.key.startsWith('err_') || entry.key.endsWith('_label')) {
        continue;
      }
      final enVal = entry.value['en']?.toLowerCase() ?? '';
      final arVal = entry.value['ar']?.toLowerCase() ?? '';
      final keyVal = entry.key.toLowerCase().replaceAll('_', ' ');

      if (cleanInput == enVal || cleanInput == arVal || cleanInput == keyVal || cleanInput == entry.key.toLowerCase()) {
        return entry.key;
      }
    }
    return input.toUpperCase().replaceAll(' ', '_');
  }

  final Map<String, List<String>> _structure = {
    'ENTRANCE':    ['ROOM_216A', 'TOILET_1'],
    'ROOM_216A':   ['ENTRANCE', 'ROOM_216B'],
    'ROOM_216B':   ['ROOM_216A', 'ROOM_217A'],
    'ROOM_217A':   ['ROOM_216B', 'ROOM_217B'],
    'ROOM_217B':   ['ROOM_217A', 'CORNER_1'],
    'TOILET_1':    ['ENTRANCE', 'TOILET_2'],
    'TOILET_2':    ['TOILET_1', 'ROOM_212'],
    'CORNER_1':    ['ROOM_217B', 'ROOM_219A'],
    'ROOM_219A':   ['CORNER_1', 'ROOM_219B'],
    'ROOM_219B':   ['ROOM_219A', 'DR_OFFICE_1'],
    'DR_OFFICE_1': ['ROOM_219B', 'ROOM_220'],
    'ROOM_220':    ['DR_OFFICE_1', 'DR_OFFICE_2'],
    'DR_OFFICE_2': ['ROOM_220', 'ROOM_206'],
    'ROOM_206':    ['DR_OFFICE_2', 'ROOM_207'],
    'ROOM_207':    ['ROOM_206', 'ROOM_208'],
    'ROOM_208':    ['ROOM_207', 'DEAN_OFFICE'],
    'DEAN_OFFICE': ['ROOM_208', 'ROOM_210'],
    'ROOM_210':    ['DEAN_OFFICE', 'ROOM_211'],
    'ROOM_211':    ['ROOM_210', 'ROOM_212'],
    'ROOM_212':    ['ROOM_211'],
  };

  Map<String, List<String>> _buildGraph() {
    final Map<String, List<String>> graph = {};
    _structure.forEach((node, neighbors) {
      graph.putIfAbsent(node, () => []);
      for (final n in neighbors) {
        if (!graph[node]!.contains(n)) graph[node]!.add(n);
        graph.putIfAbsent(n, () => []);
        if (!graph[n]!.contains(node)) graph[n]!.add(node);
      }
    });
    return graph;
  }

  List<String>? _bfs(String start, String dest) {
    if (start == dest) return [start];
    final graph = _buildGraph();
    if (!graph.containsKey(start)) return null;
    if (!graph.containsKey(dest))  return null;

    final queue   = Queue<List<String>>();
    final visited = <String>{start};
    queue.add([start]);

    while (queue.isNotEmpty) {
      final path      = queue.removeFirst();
      final node      = path.last;
      final neighbors = graph[node] ?? [];

      for (final neighbor in neighbors) {
        if (visited.contains(neighbor)) continue;
        final newPath = [...path, neighbor];
        if (neighbor == dest) return newPath;
        visited.add(neighbor);
        queue.add(newPath);
      }
    }
    return null;
  }

  Future<void> _getPath(String lang) async {
    final startToken = _findTokenFromInput(_startController.text);
    final destToken  = _findTokenFromInput(_endController.text);

    if (startToken == null || destToken == null) {
      setState(() => _errorMessage = _getTxt('err_empty', lang));
      return;
    }

    setState(() {
      _isLoading    = true;
      _errorMessage = null;
      _pathSteps    = [];
    });

    try {
      final response = await http.post(
        Uri.parse('https://adhamohamed-indoor-navigation-graduation-project-must.hf.space/get_path'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'start': startToken, 'destination': destToken}),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final path = List<String>.from(data['path'] ?? []);
        if (path.isNotEmpty) {
          setState(() {
            _pathSteps    = path.map((e) => e.toUpperCase().replaceAll(' ', '_')).toList();
            _errorMessage = null;
            _isLoading    = false;
          });
          return;
        }
      }
    } catch (_) {
      // Fallback local execution logic using local BFS setup
    }

    final graph = _buildGraph();
    final validRoomsDisplay = _nodeCoords.keys.map((k) => _getTxt(k, lang)).join(', ');

    if (!graph.containsKey(startToken)) {
      setState(() {
        _errorMessage = '${_getTxt('err_unknown', lang)} "${_startController.text}".\n${_getTxt('err_valid', lang)} $validRoomsDisplay';
        _isLoading    = false;
      });
      return;
    }
    if (!graph.containsKey(destToken)) {
      setState(() {
        _errorMessage = '${_getTxt('err_unknown', lang)} "${_endController.text}".\n${_getTxt('err_valid', lang)} $validRoomsDisplay';
        _isLoading    = false;
      });
      return;
    }

    final path = _bfs(startToken, destToken);
    setState(() {
      _isLoading = false;
      if (path != null) {
        _pathSteps    = path;
        _errorMessage = null;
      } else {
        _errorMessage = '${_getTxt('err_no_path', lang)} ${_startController.text} و ${_endController.text}';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    // Auto-detect directionality context. If Arabic locale is active, string returns 'ar'
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final currentLang = isRtl ? 'ar' : 'en';

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        leading: BackButton(color: isDarkMode ? Colors.white70 : Colors.white),
        title: Text(
          _getTxt('title', currentLang),
          style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
        ),
        backgroundColor: isDarkMode ? const Color(0xFF1F1F1F) : const Color(0xFF1A237E),
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildInputSection(isDarkMode, currentLang),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),
          Expanded(child: _buildMap(isDarkMode, currentLang)),
          if (_pathSteps.isNotEmpty) _buildPathSteps(isDarkMode, currentLang),
        ],
      ),
    );
  }

  Widget _buildInputSection(bool isDarkMode, String lang) {
    return Container(
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        children: [
          _inputField(_startController, _getTxt('start_label', lang), Icons.my_location, Colors.blue, isDarkMode),
          const SizedBox(height: 10),
          _inputField(_endController, _getTxt('end_label', lang), Icons.flag, Colors.red, isDarkMode),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : () => _getPath(lang),
              style: ElevatedButton.styleFrom(
                backgroundColor: isDarkMode ? const Color(0xFF303F9F) : const Color(0xFF3F51B5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 22, height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                    )
                  : Text(
                      _getTxt('btn_find', lang),
                      style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w500),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputField(
    TextEditingController ctrl,
    String label,
    IconData icon,
    Color iconColor,
    bool isDarkMode,
  ) {
    return TextField(
      controller: ctrl,
      style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: isDarkMode ? Colors.white60 : Colors.black54),
        prefixIcon: Icon(icon, color: iconColor),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: isDarkMode ? Colors.white24 : Colors.grey.shade400),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: isDarkMode ? const Color(0xFF7986CB) : const Color(0xFF1A237E), width: 1.8),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
      ),
    );
  }

  Widget _buildMap(bool isDarkMode, String lang) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Container(
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF252525) : const Color(0xFFE0E0E0),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDarkMode ? const Color(0xFF37474F) : const Color(0xFF1A237E), width: 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            children: [
              InteractiveViewer(
                maxScale: 6.0,
                minScale: 0.5,
                key: ValueKey(_pathSteps.join('-') + (isDarkMode ? '-dark' : '-light')),
                child: SizedBox.expand(
                  child: CustomPaint(
                    painter: MapGraphPainter(
                      path:         _pathSteps,
                      coords:       _nodeCoords,
                      structure:    _structure,
                      localizedMap: _localizedStrings,
                      lang:         lang,
                      isDarkMode:   isDarkMode,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPathSteps(bool isDarkMode, String lang) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        border: Border(top: BorderSide(color: isDarkMode ? Colors.white12 : const Color(0xFFE0E0E0))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _getTxt('route_title', lang),
            style: TextStyle(fontSize: 13, color: isDarkMode ? Colors.white60 : Colors.grey, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6, runSpacing: 6,
            children: _pathSteps.asMap().entries.map((e) {
              final isFirst = e.key == 0;
              final isLast  = e.key == _pathSteps.length - 1;
              final dotColor = isFirst
                  ? Colors.blue
                  : isLast
                      ? Colors.red
                      : const Color(0xFF3F51B5);
              
              final displayName = _localizedStrings[e.value]?[lang] ?? e.value;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: isDarkMode ? const Color(0xFF2C2C2C) : const Color(0xFFE8EAF6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7, height: 7,
                      decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      displayName,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isDarkMode ? const Color(0xFF9FA8DA) : const Color(0xFF1A237E),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class MapGraphPainter extends CustomPainter {
  final List<String>           path;
  final Map<String, Offset>       coords;
  final Map<String, List<String>> structure;
  final Map<String, Map<String, String>> localizedMap;
  final String                   lang;
  final bool                     isDarkMode;

  const MapGraphPainter({
    required this.path,
    required this.coords,
    required this.structure,
    required this.localizedMap,
    required this.lang,
    required this.isDarkMode,
  });

  Offset _pt(String node, Size size) {
    final key = node.toUpperCase().replaceAll(' ', '_');
    final c = coords[key]!;
    return Offset(c.dx * size.width, c.dy * size.height);
  }

  Map<String, List<String>> _buildGraph() {
    final Map<String, List<String>> graph = {};
    structure.forEach((node, neighbors) {
      graph.putIfAbsent(node, () => []);
      for (final n in neighbors) {
        if (!graph[node]!.contains(n)) graph[node]!.add(n);
        graph.putIfAbsent(n, () => []);
        if (!graph[n]!.contains(node)) graph[n]!.add(node);
      }
    });
    return graph;
  }

  @override
  void paint(Canvas canvas, Size size) {
    _drawBackground(canvas, size);
    _drawEdges(canvas, size);
    _drawPath(canvas, size);
    _drawNodes(canvas, size);
    _drawMarkers(canvas, size);
  }

  void _drawBackground(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = isDarkMode ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F5);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final corridorPaint = Paint()
      ..color = isDarkMode ? const Color(0xFF2C2C2C) : const Color(0xFFE0E0E0)
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = isDarkMode ? const Color(0xFF424242) : const Color(0xFF9E9E9E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final W = size.width;
    final H = size.height;

    final topCorridor = Rect.fromLTWH(0.02*W, 0.01*H, 0.96*W, 0.16*H);
    canvas.drawRect(topCorridor, corridorPaint);
    canvas.drawRect(topCorridor, borderPaint);

    final rightCorridor = Rect.fromLTWH(0.87*W, 0.01*H, 0.12*W, 0.82*H);
    canvas.drawRect(rightCorridor, corridorPaint);
    canvas.drawRect(rightCorridor, borderPaint);

    final bottomCorridor = Rect.fromLTWH(0.02*W, 0.83*H, 0.96*W, 0.16*H);
    canvas.drawRect(bottomCorridor, corridorPaint);
    canvas.drawRect(bottomCorridor, borderPaint);

    final leftCorridor = Rect.fromLTWH(0.02*W, 0.01*H, 0.10*W, 0.98*H);
    canvas.drawRect(leftCorridor, corridorPaint);
    canvas.drawRect(leftCorridor, borderPaint);
  }

  void _drawEdges(Canvas canvas, Size size) {
    final graph = _buildGraph();
    final paint = Paint()
      ..color = isDarkMode ? const Color(0xFF424242) : const Color(0xFFBDBDBD)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final drawn = <String>{};
    graph.forEach((node, neighbors) {
      for (final n in neighbors) {
        if (!coords.containsKey(node) || !coords.containsKey(n)) continue;
        final key = ([node, n]..sort()).join('-');
        if (drawn.contains(key)) continue;
        drawn.add(key);
        canvas.drawLine(_pt(node, size), _pt(n, size), paint);
      }
    });
  }

  void _drawPath(Canvas canvas, Size size) {
    if (path.length < 2) return;

    final pts = path
        .map((n) {
          final key = n.toUpperCase().replaceAll(' ', '_');
          return coords.containsKey(key) ? _pt(key, size) : null;
        })
        .whereType<Offset>()
        .toList();

    if (pts.length < 2) return;

    final navPath = Path()..moveTo(pts[0].dx, pts[0].dy);
    for (int i = 1; i < pts.length; i++) {
      navPath.lineTo(pts[i].dx, pts[i].dy);
    }

    canvas.drawPath(navPath, Paint()
      ..color = const Color(0xFF2196F3).withValues(alpha: 0.25)
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke);

    canvas.drawPath(navPath, Paint()
      ..color = const Color(0xFF2196F3)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke);
  }

  void _drawNodes(Canvas canvas, Size size) {
    coords.forEach((key, _) {
      final pt         = _pt(key, size);
      final isOnPath   = path.contains(key);
      final isFirst    = path.isNotEmpty && path.first.toUpperCase() == key;
      final isLast     = path.isNotEmpty && path.last.toUpperCase()  == key;

      if (isFirst || isLast) return;

      final nodeColor = isOnPath
          ? const Color(0xFF2196F3)
          : (isDarkMode ? const Color(0xFF546E7A) : const Color(0xFF78909C));

      canvas.drawCircle(pt, 7, Paint()..color = nodeColor);
      canvas.drawCircle(pt, 7, Paint()
        ..color = isDarkMode ? const Color(0xFF1E1E1E) : Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5);

      final label = localizedMap[key]?[lang] ?? key;
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: isOnPath 
                ? (isDarkMode ? const Color(0xFF9FA8DA) : const Color(0xFF1A237E)) 
                : (isDarkMode ? Colors.white60 : Colors.grey.shade700),
            fontSize: 9,
            fontWeight: isOnPath ? FontWeight.w700 : FontWeight.w500,
            backgroundColor: isDarkMode 
                ? const Color(0xFF2C2C2C).withValues(alpha: 0.85)
                : Colors.white.withValues(alpha: 0.75),
          ),
        ),
        textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      )..layout();

      double dx = pt.dx - tp.width / 2;
      double dy = pt.dy + 10;

      if (pt.dy > size.height * 0.85) dy = pt.dy - tp.height - 10;
      if (pt.dx > size.width * 0.85) dx = pt.dx - tp.width - 6;
      if (pt.dx < size.width * 0.10) dx = pt.dx + 8;

      tp.paint(canvas, Offset(dx, dy));
    });
  }

  void _drawMarkers(Canvas canvas, Size size) {
    if (path.isEmpty) return;
    final first = path.first.toUpperCase().replaceAll(' ', '_');
    final last  = path.last.toUpperCase().replaceAll(' ', '_');
    if (coords.containsKey(first)) _drawPin(canvas, _pt(first, size), lang == 'ar' ? 'أ' : 'A', const Color(0xFF2196F3));
    if (coords.containsKey(last) && last != first) _drawPin(canvas, _pt(last, size), lang == 'ar' ? 'ب' : 'B', const Color(0xFFF44336));
  }

  void _drawPin(Canvas canvas, Offset center, String label, Color color) {
    const r = 13.0;
    canvas.drawCircle(
      center + const Offset(0, 2), r,
      Paint()
        ..color = Colors.black26
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawCircle(center, r, Paint()..color = color);
    canvas.drawCircle(center, r, Paint()
      ..color = isDarkMode ? const Color(0xFF1E1E1E) : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
      textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant MapGraphPainter old) =>
      old.path != path || old.coords != coords || old.structure != structure || old.isDarkMode != isDarkMode || old.lang != lang;
}