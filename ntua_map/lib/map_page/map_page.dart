import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/auth_service.dart';

import 'package:geolocator/geolocator.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';

import '../globals/colors.dart';
import '../globals/NavBar.dart';
import '../globals/XP.dart';
import 'place_detail_sheets.dart';
import 'searchbar.dart';

import '../services/profile_service.dart';
import 'package:permission_handler/permission_handler.dart';

const double initialZoom = 17.5;

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  _MapPageState createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> with WidgetsBindingObserver {
  final ProfileService _profileService = ProfileService();
  bool _notifInitStarted = false;

  final MapController _mapController = MapController();
  final ValueNotifier<double> _markerSize = ValueNotifier<double>(17.0);

  // user location state + stream
  final ValueNotifier<LocationMarkerPosition?> _userPos =
      ValueNotifier<LocationMarkerPosition?>(null);
  final StreamController<LocationMarkerPosition> _userPosStream =
      StreamController<LocationMarkerPosition>.broadcast();
  StreamSubscription<Position>? _posSub;

  // Guard to prevent updates after dispose
  bool _isDisposed = false;

  // Track if location is being initialized to prevent duplicate calls
  bool _isInitializingLocation = false;

  // NTUA Zografos
  static const LatLng targetLocation = LatLng(
    37.97772491205569,
    23.783703732406362,
  );

  final List<Map<String, dynamic>> markersData = [
    {
      'location': const LatLng(37.97780890501733, 23.784550777141877),
      'title': 'Central Restaurant',
      'type': PlaceType.restaurant,
      'coef': 0.75,
    },
    {
      'location': const LatLng(37.97847496571573, 23.781970653792584),
      'title': 'Central Library',
      'type': PlaceType.centralLibrary,
      'coef': 0.65,
    },
    {
      'location': const LatLng(37.97944237389803, 23.78280020609911),
      'title': 'Library ECE',
      'type': PlaceType.eceLibrary,
      'coef': 0.65,
    },
    {
      'location': const LatLng(37.9791, 23.7833),
      'title': 'New Building ECE',
      'type': PlaceType.building,
      'levelNames': ['Level 00', 'Level 01', 'Level 02', 'Level 03'],
      'floorImages': ['ECE0.png', 'ECE1.png', 'ECE2.png', 'ECE3.png'],
      'buildingImageAsset': "assets/floors/Building.png",
      'buildingImageTransform': [77, -5, 1.6],
      'emoji': '🏢⚡',
      'coef': 0.92,
    },
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    debugPrint('[LOC] initState -> start');
    _startLocation();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initNotificationsPermissionOnce();
    });
  }

  @override
  void dispose() {
    debugPrint('[LOC] dispose - starting cleanup');
    _isDisposed = true;

    // Remove lifecycle observer first
    WidgetsBinding.instance.removeObserver(this);

    // Cancel location subscription
    _posSub?.cancel();
    _posSub = null;

    // Close stream controller
    if (!_userPosStream.isClosed) {
      _userPosStream.close();
    }

    // Dispose value notifiers
    _userPos.dispose();
    _markerSize.dispose();

    debugPrint('[LOC] dispose - completed');
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_isDisposed) return;

    debugPrint('[LOC] lifecycle = $state');
    if (state == AppLifecycleState.resumed) {
      debugPrint('[LOC] resumed -> restarting location');
      _isInitializingLocation = false;
      _startLocation();
    } else if (state == AppLifecycleState.paused) {
      debugPrint('[LOC] paused -> canceling location subscription');
      _posSub?.cancel();
      _posSub = null;
      _isInitializingLocation = false;
    }
  }

  Future<void> _startLocation() async {
    // Prevent multiple simultaneous initialization attempts
    if (_isDisposed || _isInitializingLocation) {
      debugPrint(
        '[LOC] _startLocation() - skipped (disposed: $_isDisposed, initializing: $_isInitializingLocation)',
      );
      return;
    }

    _isInitializingLocation = true;
    debugPrint('[LOC] _startLocation() - beginning');

    // Cancel any existing subscription first
    await _posSub?.cancel();
    _posSub = null;

    try {
      // Check if location services are enabled
      final enabled = await Geolocator.isLocationServiceEnabled();
      debugPrint('[LOC] isLocationServiceEnabled = $enabled');
      if (!enabled) {
        debugPrint('[LOC] Location services OFF (common on laptops/web).');
        _isInitializingLocation = false;
        return;
      }

      // Check permissions
      var perm = await Geolocator.checkPermission();
      debugPrint('[LOC] checkPermission = $perm');

      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
        debugPrint('[LOC] requestPermission -> $perm');
      }

      if (perm == LocationPermission.denied) {
        debugPrint('[LOC] Permission denied.');
        _isInitializingLocation = false;
        return;
      }
      if (perm == LocationPermission.deniedForever) {
        debugPrint('[LOC] Permission deniedForever (enable in OS settings).');
        _isInitializingLocation = false;
        return;
      }

      // Check if disposed during async operations
      if (_isDisposed) {
        debugPrint('[LOC] Disposed during permission check, aborting');
        _isInitializingLocation = false;
        return;
      }

      // Try to get last known position first for instant display
      if (!kIsWeb && !_isDisposed) {
        try {
          final lastPos = await Geolocator.getLastKnownPosition();
          if (lastPos != null && !_isDisposed) {
            debugPrint(
              '[LOC] Using last known pos: ${lastPos.latitude}, ${lastPos.longitude}',
            );
            _setUserPos(lastPos);
          }
        } catch (e) {
          debugPrint('[LOC] Could not get last known position: $e');
        }
      }

      if (_isDisposed) {
        _isInitializingLocation = false;
        return;
      }

      // Set up position stream first
      debugPrint('[LOC] Setting up position stream...');
      _posSub =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 2,
            ),
          ).listen(
            (pos) {
              if (_isDisposed) return;
              debugPrint(
                '[LOC] Stream pos: ${pos.latitude}, ${pos.longitude} acc=${pos.accuracy}',
              );
              _setUserPos(pos);
            },
            onError: (e) {
              if (_isDisposed) return;
              debugPrint('[LOC] Stream error: $e');
            },
            cancelOnError: false,
          );

      // Then try to get current position with timeout
      debugPrint('[LOC] Getting current position...');
      try {
        final currentPos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        ).timeout(const Duration(seconds: 5));

        if (!_isDisposed) {
          debugPrint(
            '[LOC] Current pos: ${currentPos.latitude}, ${currentPos.longitude} acc=${currentPos.accuracy}',
          );
          _setUserPos(currentPos);
        }
      } on TimeoutException catch (e) {
        debugPrint(
          '[LOC] getCurrentPosition timeout: $e (stream will provide updates)',
        );
        //restart
      } catch (e) {
        debugPrint(
          '[LOC] getCurrentPosition error: $e (stream will provide updates)',
        );
      }

      debugPrint('[LOC] Location setup complete');
    } catch (e, st) {
      if (!_isDisposed) {
        debugPrint('[LOC] Exception: $e');
        debugPrint('[LOC] Stack trace: $st');
      }
    } finally {
      _isInitializingLocation = false;
    }
  }

  Future<void> _initNotificationsPermissionOnce() async {
    if (_notifInitStarted) return;
    _notifInitStarted = true;

    try {
      // ✅ Αν το MapPage ανοίγει πριν “κάτσει” το Auth, περίμενε λίγο
      final user = AuthService().currentUser;
      if (user == null) {
        // retry (μία-δύο φορές είναι αρκετές)
        _notifInitStarted = false;
        await Future.delayed(const Duration(milliseconds: 600));
        if (!mounted) return;
        return _initNotificationsPermissionOnce();
      }

      final data = await _profileService.getMyProfile();
      if (!mounted) return;

      // ✅ ΝΕΟ flag για να τρέξει 1 φορά (migration-safe)
      final bool defaultsInit =
          (data?['notificationsDefaultsInitialized'] as bool?) ?? false;
      if (defaultsInit) return;

      bool granted = true;

      // Δεν έχει νόημα στο web
      if (!kIsWeb) {
        final status = await Permission.notification.status;
        debugPrint('[NOTIF] status before request = $status');

        if (!status.isGranted) {
          final res = await Permission.notification.request();
          debugPrint('[NOTIF] request result = $res');
          granted = res.isGranted;
        }
      }

      if (!mounted) return;

      if (granted) {
        await _profileService.updateMyProfile({
          'notificationsPermissionAsked': true,
          'notificationsDefaultsInitialized': true,
          'popupnotifications': true,
          'inappnotifications': true,
          'updatenotifications': true,
        });
      } else {
        await _profileService.updateMyProfile({
          'notificationsPermissionAsked': true,
          'notificationsDefaultsInitialized': true,
        });
      }

      debugPrint('[NOTIF] init done. granted=$granted');
    } catch (e) {
      debugPrint('[NOTIF] init permission error: $e');
    }
  }

  void _setUserPos(Position p) {
    if (_isDisposed || !mounted) {
      debugPrint(
        '[LOC] _setUserPos skipped (disposed: $_isDisposed, mounted: $mounted)',
      );
      return;
    }

    try {
      final loc = LocationMarkerPosition(
        latitude: p.latitude,
        longitude: p.longitude,
        accuracy: p.accuracy,
      );

      _userPos.value = loc;

      if (!_userPosStream.isClosed) {
        _userPosStream.add(loc);
      }
    } catch (e) {
      debugPrint('[LOC] Error in _setUserPos: $e');
    }
  }

  // Focus on the blue dot
  void _recenterToUser() {
    if (_isDisposed || !mounted) return;

    final p = _userPos.value;
    if (p == null) {
      debugPrint('[LOC] Focus pressed but userPos is null');
      // Optionally show a snackbar to the user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Waiting for location...'),
            duration: Duration(seconds: 2),
          ),
        );
      }
      return;
    }

    debugPrint('[LOC] Focus -> ${p.latitude}, ${p.longitude}');
    try {
      _mapController.move(LatLng(p.latitude, p.longitude), 18.5);
    } catch (e) {
      debugPrint('[LOC] Error moving map: $e');
    }
  }

  void _zoomToMarker(LatLng point) {
    if (_isDisposed || !mounted) return;

    try {
      final currentZoom = _mapController.camera.zoom;
      final targetZoom = (currentZoom < 18.5) ? 18.5 : currentZoom;
      _mapController.move(point, targetZoom);
    } catch (e) {
      debugPrint('[LOC] Error zooming to marker: $e');
    }
  }

  void _onMapZoomChanged(double zoom) {
    if (_isDisposed) return;

    final s = 17.0 + (zoom - initialZoom) * 10;
    final newSize = (s.clamp(8.0, 48.0)).toDouble();
    if ((newSize - _markerSize.value).abs() < 0.25) return;
    _markerSize.value = newSize;
  }

  void _onMapTapped(LatLng position) {
    debugPrint('Map tapped at: ${position.latitude}, ${position.longitude}');
  }

  void _openPlaceSheet(
    PlaceType type,
    String title, {
    List<String>? levelNames,
    List<String>? floorImages,
    String? buildingImageAsset,
    List<double>? buildingImageTransform,
    double? coef,
  }) {
    if (_isDisposed || !mounted) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => PlaceBottomSheet(
        type: type,
        title: title,
        levelNames: levelNames,
        floorImages: floorImages,
        buildingImageAsset: buildingImageAsset,
        buildingImageTransform: buildingImageTransform,
        coef: coef,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: targetLocation,
              initialZoom: initialZoom.toDouble(),
              minZoom: 15.0,
              maxZoom: 20.0,
              onPositionChanged: (position, hasGesture) {
                final z = position.zoom;
                _onMapZoomChanged(z);
              },
              onTap: (tapPosition, latLng) => _onMapTapped(latLng),
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.ntuamap',
                maxNativeZoom: 19,
                keepBuffer: 1,
              ),

              // User location (dot + accuracy) - platform-specific rendering
              ValueListenableBuilder<LocationMarkerPosition?>(
                valueListenable: _userPos,
                builder: (_, pos, __) {
                  if (pos == null) return const SizedBox.shrink();

                  // Check if we're on a mobile platform that supports sensors
                  final bool isMobilePlatform =
                      defaultTargetPlatform == TargetPlatform.iOS ||
                      defaultTargetPlatform == TargetPlatform.android;

                  // On mobile: use CurrentLocationLayer with orientation
                  // On other platforms: use simple CircleMarker to avoid sensor errors
                  if (isMobilePlatform) {
                    return CurrentLocationLayer(
                      positionStream: _userPosStream.stream,
                      alignPositionOnUpdate: AlignOnUpdate.never,
                      alignDirectionOnUpdate: AlignOnUpdate.never,
                    );
                  } else {
                    // Simple marker for web/desktop without sensor dependencies
                    return CircleLayer(
                      circles: [
                        CircleMarker(
                          point: LatLng(pos.latitude, pos.longitude),
                          color: Colors.blue.withOpacity(0.15),
                          borderColor: Colors.blue,
                          borderStrokeWidth: 2,
                          radius: pos.accuracy,
                          useRadiusInMeter: true,
                        ),
                        CircleMarker(
                          point: LatLng(pos.latitude, pos.longitude),
                          color: Colors.blue,
                          borderColor: Colors.white,
                          borderStrokeWidth: 6,
                          radius: 6,
                          useRadiusInMeter: false,
                        ),
                      ],
                    );
                  }
                },
              ),

              // Markers
              ValueListenableBuilder<double>(
                valueListenable: _markerSize,
                builder: (_, markerSize, __) {
                  return MarkerLayer(
                    markers: markersData.map((marker) {
                      return Marker(
                        point: marker['location'] as LatLng,
                        width: marker['emoji'] != null
                            ? markerSize * 2
                            : markerSize,
                        height: marker['emoji'] != null
                            ? markerSize * 2
                            : markerSize,
                        child: GestureDetector(
                          onTap: () {
                            _openPlaceSheet(
                              marker['type'] as PlaceType,
                              marker['title'] as String,
                              levelNames: (marker['levelNames'] as List?)
                                  ?.cast<String>(),
                              floorImages: (marker['floorImages'] as List?)
                                  ?.cast<String>(),
                              buildingImageAsset:
                                  marker['buildingImageAsset'] as String?,
                              buildingImageTransform:
                                  (marker['buildingImageTransform'] as List?)
                                      ?.map((e) => (e as num).toDouble())
                                      .toList(),
                              coef: marker['coef'] as double?,
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color7.withAlpha(50),
                              border: Border.all(color: color11, width: 2.0),
                            ),
                            child: Center(
                              child: marker['emoji'] != null
                                  ? Text(
                                      marker['emoji']!,
                                      style: TextStyle(
                                        fontSize: markerSize / 2,
                                        color: color8,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),

          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 0,
            right: 0,
            child: Column(
              children: [
                const HeaderRow(),
                const SizedBox(height: 10),
                SearchBarClass(
                  places: markersData,
                  onPlaceSelected: _zoomToMarker,
                ),
              ],
            ),
          ),

          // Focus blue dot button
          Positioned(
            right: 20,
            bottom: 260,
            child: FloatingActionButton(
              heroTag: "myLocBtn",
              onPressed: _recenterToUser,
              shape: const CircleBorder(),
              backgroundColor: color3,
              foregroundColor: color8,
              child: const Icon(Icons.my_location),
            ),
          ),
          /*
          Positioned(
            right: 20,
            bottom: 120,
            child: FloatingActionButton(
              heroTag: "chatBtn",
              onPressed: () {
                if (mounted) {
                  dispose();
                  Navigator.pushNamed(context, '/chatbot');
                }
              },
              shape: const CircleBorder(),
              backgroundColor: color3,
              foregroundColor: color8,
              child: const Icon(Icons.chat_bubble_outline),
            ),
          ),
*/
          Positioned(
            right: 20,
            bottom: 190,
            child: FloatingActionButton(
              heroTag: "recenterBtn",
              onPressed: () {
                if (!_isDisposed && mounted) {
                  try {
                    _mapController.move(targetLocation, initialZoom);
                  } catch (e) {
                    debugPrint('[LOC] Error recentering: $e');
                  }
                }
              },
              shape: const CircleBorder(),
              backgroundColor: color3,
              foregroundColor: color8,
              child: const Icon(Icons.location_city),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 0),
    );
  }
}
