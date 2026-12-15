import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';

// Supplied at build time, never committed:
//   flutter run --dart-define=MAPBOX_TOKEN=pk.xxx
// Use a public token restricted to your app's bundle id / URL in the Mapbox dashboard.
const String _mapboxAccessToken = String.fromEnvironment('MAPBOX_TOKEN');

class FindGymScreen extends StatefulWidget {
  const FindGymScreen({super.key});

  @override
  State<FindGymScreen> createState() => _FindGymScreenState();
}

class _FindGymScreenState extends State<FindGymScreen> {
  LatLng? _currentPosition;
  List<Map<String, dynamic>> _gyms = [];
  bool _isLoading = true;
  String? _error;

  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _initializeLocation();
  }

  Future<void> _initializeLocation() async {
    try {
      Position position = await _determinePosition();
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
      });

      _searchGyms(
        position.latitude,
        position.longitude,
        centerOnResults: false,
      );
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw 'Location services are disabled.';
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw 'Location permissions are denied';
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw 'Location permissions are permanently denied.';
    }

    return await Geolocator.getCurrentPosition();
  }

  Future<void> _searchGyms(
    double lat,
    double lon, {
    String query = 'gym',
    bool centerOnResults = true,
  }) async {
    final url = Uri.parse(
      'https://api.mapbox.com/geocoding/v5/mapbox.places/${Uri.encodeComponent(query)}.json?proximity=$lon,$lat&access_token=$_mapboxAccessToken&limit=10',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final features = data['features'] as List;

        setState(() {
          _gyms = features.map((f) {
            final center = f['center'];
            return {
              'id': f['id'],
              'name': f['text'],
              'address': f['place_name'],
              'lat': center[1],
              'lon': center[0],
            };
          }).toList();
          _isLoading = false;

          if (centerOnResults && _gyms.isNotEmpty) {
            _mapController.move(LatLng(_gyms[0]['lat'], _gyms[0]['lon']), 15.0);
          }
        });
      } else {
        throw 'Failed to load gyms';
      }
    } catch (e) {
      setState(() {
        // Generic message: the exception text can contain the request URL,
        // i.e. the access token and the user's precise location.
        _error = 'Could not search for gyms. Check your connection and try again.';
        _isLoading = false;
      });
      debugPrint('Gym search failed: ${e.runtimeType}');
    }
  }

  void _showGymDetails(Map<String, dynamic> gym) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                gym['name'],
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                gym['address'],
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final url = Uri.parse(
                      'https://www.google.com/maps/search/?api=1&query=${gym['lat']},${gym['lon']}',
                    );
                    launchUrl(url, mode: LaunchMode.externalApplication);
                  },
                  icon: const Icon(Icons.navigation, color: Colors.white),
                  label: const Text(
                    'Navigate',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFA9251A),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  final int _index = 4;
  Color get _red => const Color(0xFFA9251A);

  void _onTap(int i) {
    if (i == _index) return;
    switch (i) {
      case 0:
        Navigator.pushReplacementNamed(context, '/home');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/workouts');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/activity');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/splits');
        break;
      case 4:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_mapboxAccessToken.isEmpty) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Map unavailable: build with --dart-define=MAPBOX_TOKEN=<your token>.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ),
      );
    }
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFA9251A)),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(
                _error!,
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _initializeLocation,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentPosition!,
              initialZoom: 14.0,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://api.mapbox.com/styles/v1/mapbox/dark-v10/tiles/256/{z}/{x}/{y}@2x?access_token=$_mapboxAccessToken',
                userAgentPackageName: 'com.example.mobile_develeopment_gym',
              ),
              MarkerLayer(
                markers: [
                  // User Location (Blue Dot)
                  Marker(
                    point: _currentPosition!,
                    width: 60,
                    height: 60,
                    child: const Icon(
                      Icons.my_location,
                      color: Colors.blueAccent,
                      size: 30,
                    ),
                  ),
                  // Gym Markers (Red Pins)
                  ..._gyms.map(
                    (gym) => Marker(
                      point: LatLng(gym['lat'], gym['lon']),
                      width: 60,
                      height: 60,
                      child: GestureDetector(
                        onTap: () => _showGymDetails(gym),
                        child: const Icon(
                          Icons.location_on,
                          color: Color(0xFFA9251A),
                          size: 40,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            bottom: 20,
            right: 20,
            child: FloatingActionButton(
              backgroundColor: const Color(0xFFA9251A),
              child: const Icon(Icons.my_location, color: Colors.white),
              onPressed: () {
                if (_currentPosition != null) {
                  _mapController.move(_currentPosition!, 15.0);
                }
              },
            ),
          ),
          // Search Bar
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search for gyms, yoga, crossfit...',
                  hintStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: IconButton(
                    icon: const Icon(Icons.search, color: Color(0xFFA9251A)),
                    onPressed: () {
                      if (_searchController.text.isNotEmpty &&
                          _currentPosition != null) {
                        _searchGyms(
                          _currentPosition!.latitude,
                          _currentPosition!.longitude,
                          query: _searchController.text,
                        );
                      }
                    },
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear, color: Colors.white54),
                    onPressed: () {
                      _searchController.clear();
                      if (_currentPosition != null) {
                        _searchGyms(
                          _currentPosition!.latitude,
                          _currentPosition!.longitude,
                        );
                      }
                    },
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                ),
                onSubmitted: (value) {
                  if (value.isNotEmpty && _currentPosition != null) {
                    _searchGyms(
                      _currentPosition!.latitude,
                      _currentPosition!.longitude,
                      query: value,
                    );
                  }
                },
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: _onTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF1A1A1A),
        selectedItemColor: _red,
        unselectedItemColor: Colors.white54,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center_rounded),
            label: 'Workouts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_fire_department_rounded),
            label: 'Activity',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.view_week_rounded),
            label: 'Splits',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_rounded),
            label: 'Find Gym',
          ),
        ],
      ),
    );
  }
}
