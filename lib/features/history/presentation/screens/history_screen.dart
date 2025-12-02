import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/mock_history_data.dart';
import '../../../home/presentation/widgets/ride_list_item.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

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
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: MockHistoryData.historyRides.length,
        itemBuilder: (context, index) {
          final ride = MockHistoryData.historyRides[index];
          return RideListItem(
            ride: ride,
            showSlider: false,
            onTap: () {
              context.push('/ride-details', extra: ride);
            },
          );
        },
      ),
    );
  }
}
