import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/mock_accepted_rides_data.dart';
import '../../../home/presentation/widgets/ride_list_item.dart';

class MyRidesScreen extends StatelessWidget {
  const MyRidesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: Text(
          'My Rides',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: MockAcceptedRidesData.acceptedRides.length,
        itemBuilder: (context, index) {
          final ride = MockAcceptedRidesData.acceptedRides[index];
          return RideListItem(
            ride: ride,
            showSlider: false,
            onTap: () {
              final rideWithFlag = Map<String, dynamic>.from(ride);
              rideWithFlag['showActionButtons'] = false;
              context.push('/home/ride-details', extra: rideWithFlag);
            },
          );
        },
      ),
    );
  }
}
