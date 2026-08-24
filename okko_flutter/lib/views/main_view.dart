import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sqflite/sqflite.dart';
import 'package:geocoding/geocoding.dart';
import '../models/stay.dart';
import '../services/database_service.dart';
import '../services/sync_service.dart';
import 'components/liquid_background.dart';
import 'components/glass_card.dart';
import 'components/header_widget.dart';
import 'components/search_bar.dart';
import 'components/category_row.dart';
import 'components/highlight_card.dart';
import 'components/stay_card.dart';
import 'stay_detail_view.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  List<Stay> _stays = Stay.sampleData;
  String _selectedCategory = "Tất cả";
  String _searchText = "";
  bool _isSearchFocused = false;
  String? _currentLocationName;

  final List<String> _categories = ["Tất cả", "Homestay", "Hotel", "Motel"];

  @override
  void initState() {
    super.initState();
    _loadStays();
  }

  Future<void> _loadStays() async {
    // 1. Automatically locate user and search stays for actual location on startup
    await _getCurrentLocationAndFetchStays(showErrorAlert: false, isInitial: true);

    // 2. Run scheduled weekly sync check in the background
    SyncService.checkAndSync().then((didSync) async {
      if (didSync) {
        // If data was updated from remote, reload database and refresh UI
        final updatedStays = await DatabaseService.instance.getAllStays();
        if (mounted && _stays.isEmpty) {
          setState(() {
            _stays = updatedStays;
          });
        }
      }
    });
  }

  List<Stay> get _filteredStays {
    return _stays.where((stay) {
      final matchesCategory = _selectedCategory == "Tất cả" ||
          stay.type.toLowerCase() == _selectedCategory.toLowerCase();
      final matchesSearch = _searchText.isEmpty ||
          stay.name.toLowerCase().contains(_searchText.toLowerCase()) ||
          stay.location.toLowerCase().contains(_searchText.toLowerCase()) ||
          stay.note.toLowerCase().contains(_searchText.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _dismissSearchFocus() {
    if (_isSearchFocused) {
      setState(() {
        _isSearchFocused = false;
      });
      FocusScope.of(context).unfocus();
    }
  }

  void _navigateToDetail(Stay stay) {
    _dismissSearchFocus();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StayDetailView(
          stay: stay,
          onStayUpdated: (updatedStay) {
            setState(() {
              final idx = _stays.indexWhere((s) => s.id == updatedStay.id);
              if (idx != -1) {
                _stays[idx] = updatedStay;
              }
            });
          },
        ),
      ),
    );
  }

  Future<void> _getCurrentLocationAndFetchStays({
    bool showErrorAlert = true, 
    bool isInitial = false,
  }) async {
    if (mounted && !isInitial) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Đang xác định vị trí & tìm kiếm chỗ ở xung quanh...',
                  style: TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
          duration: Duration(seconds: 10),
        ),
      );
    }

    try {
      // 1. Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (showErrorAlert && mounted) {
          _showAlertDialog('Thông báo', 'Dịch vụ vị trí bị tắt. Vui lòng bật GPS trên thiết bị.');
        }
        await _loadAllStaysFallback();
        return;
      }

      // 2. Check and request permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (showErrorAlert && mounted) {
            _showAlertDialog('Thông báo', 'Quyền truy cập vị trí bị từ chối.');
          }
          await _loadAllStaysFallback();
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        if (showErrorAlert && mounted) {
          _showAlertDialog('Thông báo', 'Quyền vị trí bị từ chối vĩnh viễn. Vui lòng cấp quyền trong cài đặt thiết bị.');
        }
        await _loadAllStaysFallback();
        return;
      } 

      // 3. Fetch GPS position with optimized timeout settings to prevent hangs
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 5),
        ),
      );
      
      debugPrint('GPS User Position: Lat: ${position.latitude}, Lon: ${position.longitude}');

      // Reverse geocode user coordinates immediately to get city/area name
      String detectedCity = 'khu vực của bạn';
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (placemarks.isNotEmpty) {
          final pm = placemarks.first;
          detectedCity = pm.subAdministrativeArea ?? pm.locality ?? pm.administrativeArea ?? 'khu vực của bạn';
        }
      } catch (e) {
        debugPrint('Reverse geocoding error: $e');
      }

      if (mounted) {
        setState(() {
          _currentLocationName = detectedCity;
        });
      }

      // 4. Crawl stays, fetch from OpenStreetMap (OSM) live, or query SQLite stays near coordinates within 15km
      var crawledStays = await SyncService.crawlNearbyStays(
        position.latitude,
        position.longitude,
        radiusKm: 15.0,
      );

      // If backend API returned empty (unconfigured), fetch real lodgings from OpenStreetMap API!
      if (crawledStays.isEmpty) {
        crawledStays = await SyncService.fetchRealOsmStays(
          position.latitude,
          position.longitude,
          radiusMeters: 15000,
        );
      }

      // If both are empty, check if we have matching stays in local SQLite
      if (crawledStays.isEmpty) {
        crawledStays = await DatabaseService.instance.getNearbyStays(
          latitude: position.latitude,
          longitude: position.longitude,
          maxDistanceKm: 15.0,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      
      if (crawledStays.isEmpty) {
        // Show alert dialog if no stays found within 15km
        _showAlertDialog(
          'Không tìm thấy kết quả', 
          'Không tìm thấy nơi cư trú nào xung quanh bạn trong bán kính 15km. Hệ thống sẽ tự động hiển thị danh sách các chỗ nghỉ dự phòng tại khu vực $detectedCity.'
        );

        debugPrint('Generating mock stays at GPS position in $detectedCity...');
        final mockStays = [
          Stay(
            id: 'mock_local_1_${position.latitude}',
            name: 'Homestay Cỏ Xanh ($detectedCity)',
            location: 'Cách vị trí của bạn 0.8 km • $detectedCity',
            type: 'Homestay',
            price: '550k/đêm',
            rating: 4.8,
            note: 'Homestay vườn sinh thái xanh mát tại $detectedCity, chủ nhà siêu thân thiện.',
            iconName: 'terrain',
            color: const Color(0xFF4F8F7A),
            latitude: position.latitude + 0.005,
            longitude: position.longitude - 0.003,
            reviews: [],
          ),
          Stay(
            id: 'mock_local_2_${position.latitude}',
            name: 'Grand Central Hotel ($detectedCity)',
            location: 'Cách vị trí của bạn 1.5 km • Trung tâm $detectedCity',
            type: 'Hotel',
            price: '1.2tr/đêm',
            rating: 4.7,
            note: 'Khách sạn sang trọng đầy đủ tiện nghi tại $detectedCity, hồ bơi vô cực.',
            iconName: 'business',
            color: const Color(0xFF296EAB),
            latitude: position.latitude - 0.008,
            longitude: position.longitude + 0.006,
            reviews: [],
          ),
          Stay(
            id: 'mock_local_3_${position.latitude}',
            name: 'Nhà nghỉ Hoa Hồng ($detectedCity)',
            location: 'Cách vị trí của bạn 2.1 km • $detectedCity',
            type: 'Motel',
            price: '300k/đêm',
            rating: 4.2,
            note: 'Nhà nghỉ bình dân sạch sẽ tại $detectedCity, an ninh tốt, mở cửa 24/7.',
            iconName: 'hotel',
            color: const Color(0xFFBF6B47),
            latitude: position.latitude + 0.012,
            longitude: position.longitude - 0.010,
            reviews: [],
          ),
        ];

        final db = await DatabaseService.instance.database;
        for (var stay in mockStays) {
          await db.insert(
            'stays',
            {
              'id': stay.id,
              'name': stay.name,
              'location': stay.location,
              'type': stay.type,
              'price': stay.price,
              'rating': stay.rating,
              'note': stay.note,
              'iconName': stay.iconName,
              'color': '0x${stay.color.toARGB32().toRadixString(16).toUpperCase()}',
              'latitude': stay.latitude,
              'longitude': stay.longitude,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        if (!mounted) return;
        setState(() {
          _stays = mockStays;
          _currentLocationName = detectedCity;
          _searchText = ""; 
          _selectedCategory = "Tất cả";
        });
      } else {
        if (!mounted) return;
        setState(() {
          _stays = crawledStays;
          _currentLocationName = detectedCity;
          _searchText = ""; 
          _selectedCategory = "Tất cả";
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Đã hiển thị ${crawledStays.length} chỗ ở tương ứng quanh $detectedCity!'),
            backgroundColor: const Color(0xFF1E6059),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      debugPrint('GPS Location Error: $e');
      if (showErrorAlert && mounted) {
        _showAlertDialog('Lỗi định vị', 'Không thể lấy vị trí của bạn: $e');
      }
      await _loadAllStaysFallback();
    }
  }

  Future<void> _loadAllStaysFallback() async {
    final allStays = await DatabaseService.instance.getAllStays();
    if (mounted) {
      setState(() {
        _stays = allStays.isNotEmpty ? allStays : Stay.sampleData;
      });
    }
  }

  void _showAlertDialog(String title, String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đồng ý'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredStays;

    return Scaffold(
      body: Stack(
        children: [
          GestureDetector(
            onTap: _dismissSearchFocus,
            child: const LiquidBackground(),
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: GestureDetector(
                onTap: _dismissSearchFocus,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: GlassCard(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HeaderWidget(
                          locationName: _currentLocationName,
                          onLocationTap: () => _getCurrentLocationAndFetchStays(showErrorAlert: true),
                        ),
                        const SizedBox(height: 24),
                        SearchBarWidget(
                          text: _searchText,
                          isFocused: _isSearchFocused,
                          onChanged: (val) {
                            setState(() {
                              _searchText = val;
                            });
                          },
                          onFocusChanged: (focused) {
                            setState(() {
                              _isSearchFocused = focused;
                            });
                          },
                          onLocationPressed: _getCurrentLocationAndFetchStays,
                        ),
                        const SizedBox(height: 24),
                        CategoryRow(
                          categories: _categories,
                          selectedCategory: _selectedCategory,
                          onSelected: (cat) {
                            setState(() {
                              _selectedCategory = cat;
                            });
                          },
                        ),
                        const SizedBox(height: 24),
                        if (filtered.isEmpty) ...[
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 60.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.house_outlined,
                                    size: 40,
                                    color: const Color(0xFF1E6059).withValues(alpha: 0.6),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    "Không tìm thấy địa điểm nào phù hợp.",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ] else ...[
                          HighlightCard(
                            stay: filtered[0],
                            onTap: () => _navigateToDetail(filtered[0]),
                          ),
                          if (filtered.length > 1) ...[
                            const SizedBox(height: 24),
                            const Text(
                              "Được đánh giá cao",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 14),
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: filtered.length - 1,
                              separatorBuilder: (c, i) => const SizedBox(height: 14),
                              itemBuilder: (context, index) {
                                final stay = filtered[index + 1];
                                return StayCard(
                                  stay: stay,
                                  onTap: () => _navigateToDetail(stay),
                                );
                              },
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
