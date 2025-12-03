import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/constants/app_colors.dart';
import '../widgets/ride_list_item.dart';
import '../../data/services/ride_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final MapController _mapController = MapController();
  final _rideService = RideService();
  List<dynamic> _availableRides = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAvailableRides();
  }

  Future<void> _fetchAvailableRides() async {
    try {
      final rides = await _rideService.getAvailableRides();
      if (mounted) {
        setState(() {
          _availableRides = rides;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to load rides: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use first ride for map center if available, else default
    final currentRide = _availableRides.isNotEmpty
        ? _availableRides[_currentIndex]
        : null;

    // Parse coordinates from ride data
    // API returns flat structure: pickup_lat, pickup_lng, etc.
    final pickup = currentRide != null
        ? LatLng(
            (currentRide['pickup_lat'] as num).toDouble(),
            (currentRide['pickup_lng'] as num).toDouble(),
          )
        : null;
    final dropoff = currentRide != null
        ? LatLng(
            (currentRide['dropoff_lat'] as num).toDouble(),
            (currentRide['dropoff_lng'] as num).toDouble(),
          )
        : null;

    // Simple route line (straight line for now)
    final routePoints = pickup != null && dropoff != null
        ? [pickup, dropoff]
        : <LatLng>[];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'Available Rides',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: Colors.white.withOpacity(0.9),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
            onPressed: _fetchAvailableRides,
          ),
          IconButton(
            icon: const Icon(
              Icons.person_outline,
              color: AppColors.textPrimary,
            ),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Map Section (Full Screen)
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: pickup ?? const LatLng(6.9271, 79.8612),
              initialZoom: 13.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.vojo_service',
              ),
              if (routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: routePoints,
                      strokeWidth: 4.0,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  if (pickup != null)
                    Marker(
                      point: pickup,
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.green,
                        size: 40,
                      ),
                    ),
                  if (dropoff != null)
                    Marker(
                      point: dropoff,
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 40,
                      ),
                    ),
                ],
              ),
            ],
          ),
          // Ride Cards Section (Bottom Overlap)
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_availableRides.isEmpty)
            Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('No available rides found'),
              ),
            )
          else
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 350, // Fixed height for the card area
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                  child: PageView.builder(
                    controller: PageController(viewportFraction: 0.9),
                    itemCount: _availableRides.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentIndex = index;
                      });
                      final newRide = _availableRides[index];
                      final newPickup = LatLng(
                        (newRide['pickup_lat'] as num).toDouble(),
                        (newRide['pickup_lng'] as num).toDouble(),
                      );
                      _mapController.move(newPickup, 13.0);
                    },
                    itemBuilder: (context, index) {
                      final ride = _availableRides[index];
                      // Map API response to UI model if needed, or pass directly if compatible
                      // Assuming RideListItem can handle the map or we need to adapt it
                      // For now passing 'ride' map directly, assuming RideListItem expects a Map
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 16,
                        ),
                        child: RideListItem(
                          ride: ride,
                          onTap: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            try {
                              setState(() => _isLoading = true);
                              await _rideService.acceptRide(ride['id']);
                              if (mounted) {
                                messenger.showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Ride accepted successfully!',
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                                _fetchAvailableRides(); // Refresh list
                              }
                            } catch (e) {
                              if (mounted) {
                                setState(() => _isLoading = false);
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text('Failed to accept ride: $e'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
