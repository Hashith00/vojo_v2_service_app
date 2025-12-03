import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../home/data/services/ride_service.dart';
import '../../../home/presentation/widgets/ride_list_item.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _rideService = RideService();
  Map<String, List<dynamic>> _groupedRides = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    try {
      final rides = await _rideService.getDriverHistory();
      if (mounted) {
        setState(() {
          _groupedRides = _groupRidesByMonth(rides);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to load history: $e')));
      }
    }
  }

  Map<String, List<dynamic>> _groupRidesByMonth(List<dynamic> rides) {
    final Map<String, List<dynamic>> grouped = {};
    for (var ride in rides) {
      final date = DateTime.fromMillisecondsSinceEpoch(
        (ride['created_at'] as int) * 1000,
      );
      final monthYear = DateFormat('MMMM yyyy').format(date);
      if (!grouped.containsKey(monthYear)) {
        grouped[monthYear] = [];
      }
      grouped[monthYear]!.add(ride);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: Text(
          'Ride History',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _groupedRides.isEmpty
          ? Center(
              child: Text(
                'No ride history',
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _groupedRides.length,
              itemBuilder: (context, index) {
                final monthYear = _groupedRides.keys.elementAt(index);
                final rides = _groupedRides[monthYear]!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        monthYear,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    ...rides.map(
                      (ride) => RideListItem(
                        ride: ride,
                        showSlider: false,
                        onTap: () {
                          // Navigate to details if needed
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
