import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

import 'package:slide_to_act/slide_to_act.dart';

class RideListItem extends StatelessWidget {
  final Map<String, dynamic> ride;
  final VoidCallback onTap;
  final bool showSlider;

  const RideListItem({
    super.key,
    required this.ride,
    required this.onTap,
    this.showSlider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.inputBackground,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            ride['datetime'] ??
                                (ride['booked_at'] != null
                                    ? DateTime.fromMillisecondsSinceEpoch(
                                        (ride['booked_at'] as int) * 1000,
                                      ).toString().split(' ')[0]
                                    : 'Now'),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textSecondary,
                                ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.inputBackground,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            ride['distance'] ??
                                '${ride['distance_km'] ?? 0} km',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const Gap(12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${ride['currency'] ?? '\$'} ${ride['price'] ?? ride['estimated_price'] ?? 0}',
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                    const Gap(16),
                    Row(
                      children: [
                        Column(
                          children: [
                            const Icon(
                              Icons.circle,
                              size: 12,
                              color: AppColors.primary,
                            ),
                            Container(
                              height: 40,
                              width: 2,
                              color: AppColors.inputBorder,
                            ),
                            const Icon(
                              Icons.location_on,
                              size: 16,
                              color: AppColors.secondary,
                            ),
                          ],
                        ),
                        const Gap(12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ride['pickup'] ?? 'Pickup Location',
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                ride['pickup_address'] ?? 'Unknown Address',
                                style: Theme.of(context).textTheme.bodyMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const Gap(16),
                              Text(
                                ride['dropoff'] ?? 'Dropoff Location',
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                ride['dropoff_address'] ?? 'Unknown Address',
                                style: Theme.of(context).textTheme.bodyMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (showSlider) ...[
                const Gap(24),
                SlideAction(
                  borderRadius: 12,
                  elevation: 0,
                  innerColor: AppColors.primary,
                  outerColor: AppColors.inputBackground,
                  sliderButtonIcon: const Icon(
                    Icons.arrow_forward,
                    color: Colors.white,
                  ),
                  text: 'Slide to accept ride',
                  textStyle: GoogleFonts.plusJakartaSans(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  onSubmit: () async {
                    await Future.delayed(const Duration(seconds: 1));
                    if (context.mounted) {
                      onTap();
                    }
                    return null;
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
