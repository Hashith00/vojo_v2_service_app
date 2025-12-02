import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/mock_rides_data.dart';
import '../widgets/ride_list_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    final currentRide = MockRidesData.unassignedRides[_currentIndex];
    final routePoints = currentRide['route'] as List<LatLng>? ?? [];
    final pickup = currentRide['pickupLocation'] as LatLng?;
    final dropoff = currentRide['dropoffLocation'] as LatLng?;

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
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 350, // Fixed height for the card area
            child: Container(
              decoration: BoxDecoration(
                color: Colors
                    .transparent, // Transparent to let map show through corners if needed, but cards have their own background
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
                  itemCount: MockRidesData.unassignedRides.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                    final newRide = MockRidesData.unassignedRides[index];
                    final newPickup = newRide['pickupLocation'] as LatLng?;
                    if (newPickup != null) {
                      _mapController.move(newPickup, 13.0);
                    }
                  },
                  itemBuilder: (context, index) {
                    final ride = MockRidesData.unassignedRides[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 16,
                      ),
                      child: RideListItem(
                        ride: ride,
                        onTap: () {
                          // The tap action is now handled by the slider for accepting
                          // But we can still navigate to details if needed, or just accept
                          context.push(
                            '/my-rides',
                          ); // Navigate to My Rides on accept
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
