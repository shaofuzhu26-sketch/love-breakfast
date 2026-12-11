import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CampusLocation {
  final int id;
  final String name;
  final String shortName;
  final String category;
  final LatLng pos;
  final String desc;

  const CampusLocation({
    required this.id,
    required this.name,
    required this.shortName,
    required this.category,
    required this.pos,
    required this.desc,
  });

  factory CampusLocation.fromMap(Map<String, dynamic> map) {
    return CampusLocation(
      id: map['id'] ?? 0,
      name: map['name'] ?? '',
      shortName: map['short_name'] ?? map['name'] ?? '',
      category: map['category'] ?? '',
      pos: LatLng(
        (map['lat'] as num).toDouble(),
        (map['lng'] as num).toDouble(),
      ),
      desc: map['description'] ?? '',
    );
  }
}

class ImacMapPage extends StatefulWidget {
  const ImacMapPage({super.key});

  @override
  State<ImacMapPage> createState() => _ImacMapPageState();
}

class _ImacMapPageState extends State<ImacMapPage> {
  final MapController _mapController = MapController();

  List<CampusLocation> _allLocations = [];
  String _selectedCategory = '全部';
  bool _isLoading = true;

  final Map<String, String> _categoryMap = {
    '全部': 'all',
    '電腦': 'computer',
    '便利店': 'convenience_store',
    '餐廳': 'restaurant',
    'AED': 'aed',
  };

  @override
  void initState() {
    super.initState();
    _fetchLocations();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _fetchLocations() async {
    try {
      final response = await Supabase.instance.client
          .from('campus_locations')
          .select();

      final data = response as List<dynamic>;
      setState(() {
        _allLocations = data
            .map((item) => CampusLocation.fromMap(item as Map<String, dynamic>))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('下載資料失敗: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<CampusLocation> get _filteredLocations {
    if (_selectedCategory == '全部') {
      return _allLocations;
    }
    final targetCode = _categoryMap[_selectedCategory];
    return _allLocations
        .where((loc) => loc.category == targetCode)
        .toList();
  }

  String _getCategoryChineseName(String code) {
    final entry = _categoryMap.entries.firstWhere(
          (e) => e.value == code,
      orElse: () => MapEntry(code, code),
    );
    return entry.key;
  }

  // 第四張綠底（PPT 第 34 頁）：根據類別回傳對應的顏色
  Color _getCategoryColor(String category) {
    switch (category) {
      case 'computer':
        return Colors.blue;
      case 'convenience_store':
        return Colors.green;
      case 'restaurant':
        return Colors.orange;
      case 'aed':
        return Colors.red;
      default:
        return Colors.deepPurple;
    }
  }

  // 第四張綠底（PPT 第 34 頁）：根據類別回傳對應的 Icon
  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'computer':
        return Icons.computer;
      case 'convenience_store':
        return Icons.store;
      case 'restaurant':
        return Icons.restaurant;
      case 'aed':
        return Icons.favorite; // 急救 AED 愛心圖示
      default:
        return Icons.location_on;
    }
  }

  void _zoomIn() {
    final currentZoom = _mapController.camera.zoom;
    _mapController.move(_mapController.camera.center, currentZoom + 1.0);
  }

  void _zoomOut() {
    final currentZoom = _mapController.camera.zoom;
    _mapController.move(_mapController.camera.center, currentZoom - 1.0);
  }

  void _showBuildingInfo(BuildContext context, CampusLocation loc) {
    final markerColor = _getCategoryColor(loc.category);
    final markerIcon = _getCategoryIcon(loc.category);

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: markerColor,
                  radius: 18,
                  child: Icon(markerIcon, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    loc.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '類別：${_getCategoryChineseName(loc.category)}',
              style: TextStyle(
                fontSize: 14,
                color: markerColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(loc.desc, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('校園導覽圖'),
      ),
      body: Column(
        children: [
          // 上方中文分類按鈕區
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                children: _categoryMap.keys.map((chineseLabel) {
                  final isSelected = _selectedCategory == chineseLabel;
                  return FilterChip(
                    label: Text(chineseLabel),
                    selected: isSelected,
                    onSelected: (bool selected) {
                      setState(() {
                        _selectedCategory = chineseLabel;
                      });
                    },
                  );
                }).toList(),
              ),
            ),
          ),
          // 下方 OSM 地圖區 + 自訂顏色與 Icon 標記 + 右下角 Zoom 按鈕
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: const MapOptions(
                    initialCenter: LatLng(24.9885, 121.5475),
                    initialZoom: 16.5,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.ai1127',
                    ),
                    MarkerLayer(
                      markers: _filteredLocations.map((loc) {
                        final markerColor =
                        _getCategoryColor(loc.category);
                        final markerIcon = _getCategoryIcon(loc.category);

                        return Marker(
                          point: loc.pos,
                          width: 85,
                          height: 65,
                          child: GestureDetector(
                            onTap: () => _showBuildingInfo(context, loc),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: markerColor,
                                    shape: BoxShape.circle,
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 4,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    markerIcon,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.85),
                                    borderRadius:
                                    BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    loc.shortName,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                // 右下角放大/縮小控制按鈕
                Positioned(
                  right: 16,
                  bottom: 24,
                  child: Column(
                    children: [
                      FloatingActionButton.small(
                        heroTag: 'zoom_in_btn',
                        onPressed: _zoomIn,
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                        child: const Icon(Icons.add),
                      ),
                      const SizedBox(height: 8),
                      FloatingActionButton.small(
                        heroTag: 'zoom_out_btn',
                        onPressed: _zoomOut,
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                        child: const Icon(Icons.remove),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}