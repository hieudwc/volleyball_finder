import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/app/theme.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/utils/currency_formatter.dart';
import 'package:volleyball_finder/core/widgets/court_tag.dart';
import 'package:volleyball_finder/core/widgets/error_view.dart';
import 'package:volleyball_finder/core/widgets/rating_stars.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_detail_cubit.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_detail_state.dart';
import 'package:volleyball_finder/features/courts/presentation/widgets/court_placeholder_image.dart';

/// Màn hình chi tiết thông tin một sân bóng chuyền.
class CourtDetailScreen extends StatelessWidget {
  const CourtDetailScreen({
    super.key,
    required this.courtId,
  });

  final String courtId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CourtDetailCubit(
        courtRepository: getIt<CourtRepository>(),
      )..loadCourt(courtId),
      child: _CourtDetailView(courtId: courtId),
    );
  }
}

class _CourtDetailView extends StatelessWidget {
  const _CourtDetailView({required this.courtId});

  final String courtId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.courtDetailTitle),
      ),
      body: BlocBuilder<CourtDetailCubit, CourtDetailState>(
        builder: (context, state) {
          switch (state.status) {
            case CourtDetailStatus.initial:
            case CourtDetailStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case CourtDetailStatus.failure:
              return ErrorView(
                message: state.errorMessage ?? AppStrings.genericError,
                onRetry: () =>
                    context.read<CourtDetailCubit>().loadCourt(courtId),
              );
            case CourtDetailStatus.success:
              final court = state.court;
              if (court == null) {
                return ErrorView(
                  message: AppStrings.courtNotFound,
                  onRetry: () =>
                      context.read<CourtDetailCubit>().loadCourt(courtId),
                );
              }
              return _CourtDetailContent(court: court);
          }
        },
      ),
    );
  }
}

class _CourtDetailContent extends StatelessWidget {
  const _CourtDetailContent({required this.court});

  final Court court;

  Future<void> _callOwner(BuildContext context) async {
    final phone = court.phone?.trim();
    if (phone == null || phone.isEmpty) {
      _showMessage(context, AppStrings.contactUnavailable);
      return;
    }

    final uri = Uri(scheme: 'tel', path: phone);
    final launched = await launchUrl(uri);
    if (!launched && context.mounted) {
      _showMessage(context, AppStrings.cannotOpenPhone);
    }
  }

  Future<void> _openZalo(BuildContext context) async {
    final zaloNumber = court.zalo?.trim();
    if (zaloNumber == null || zaloNumber.isEmpty) return;

    final uri = Uri.parse('https://zalo.me/$zaloNumber');
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      _showMessage(context, AppStrings.cannotOpenZalo);
    }
  }

  Future<void> _openGoogleMaps(BuildContext context) async {
    final lat = court.location.latitude;
    final lng = court.location.longitude;
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      _showMessage(context, AppStrings.cannotOpenMaps);
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasZalo = court.zalo != null && court.zalo!.trim().isNotEmpty;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CourtPlaceholderImage(type: court.type, height: 220),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          CourtTag(
                            label: court.type.label,
                            backgroundColor:
                                AppTheme.primaryColor.withValues(alpha: 0.14),
                            foregroundColor: AppTheme.primaryColor,
                          ),
                          RatingStars(
                            ratingAvg: court.ratingAvg,
                            ratingCount: court.ratingCount,
                            compact: false,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        court.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 20,
                            color: AppTheme.primaryColor,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${court.address}, ${court.district}, ${court.city}',
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _InfoGridCard(court: court),
                      const SizedBox(height: 16),
                      _OpenHoursCard(openHours: court.openHours),
                      if (court.amenities.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _AmenitiesCard(amenities: court.amenities),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // ----------------------------------------------------------------
        // Thanh nút dưới cùng – 2 hàng để tránh chật trên màn nhỏ 360dp
        // ----------------------------------------------------------------
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Hàng 1: Chỉ đường (full-width)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _openGoogleMaps(context),
                    icon: const Icon(Icons.directions_rounded),
                    label: const Text(AppStrings.directionsGoogleMaps),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Hàng 2: Gọi điện + Zalo (chia đều, hoặc chỉ Gọi điện)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _callOwner(context),
                        icon: const Icon(Icons.call_outlined),
                        label: const Text(AppStrings.callOwner),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.secondaryColor,
                          side: const BorderSide(color: AppTheme.secondaryColor),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    if (hasZalo) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _openZalo(context),
                          icon: const Icon(Icons.chat_bubble_outline_rounded),
                          label: const Text(AppStrings.zalo),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF0068FF),
                            side: const BorderSide(color: Color(0xFF0068FF)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoGridCard extends StatelessWidget {
  const _InfoGridCard({required this.court});

  final Court court;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _InfoRow(
              icon: Icons.payments_outlined,
              label: AppStrings.pricePerHourLabel,
              value:
                  '${CurrencyFormatter.formatPriceRange(court.priceMin, court.priceMax)}${AppStrings.perHourSuffix}',
              highlightValue: true,
            ),
            const Divider(height: 20),
            _InfoRow(
              icon: Icons.grid_view_rounded,
              label: AppStrings.courtCountLabel,
              value: '${court.courtCount} ${AppStrings.courtUnit}',
            ),
            const Divider(height: 20),
            _InfoRow(
              icon: Icons.layers_outlined,
              label: AppStrings.surfaceLabel,
              value: court.surface.label,
            ),
            const Divider(height: 20),
            _InfoRow(
              icon: Icons.stadium_outlined,
              label: AppStrings.typeLabel,
              value: court.type.label,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.highlightValue = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool highlightValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.secondaryColor),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: highlightValue
                  ? AppTheme.primaryColor
                  : AppTheme.secondaryColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _OpenHoursCard extends StatelessWidget {
  const _OpenHoursCard({required this.openHours});

  final Map<String, String> openHours;

  static const _dayOrder = [
    ('mon', AppStrings.dayMon),
    ('tue', AppStrings.dayTue),
    ('wed', AppStrings.dayWed),
    ('thu', AppStrings.dayThu),
    ('fri', AppStrings.dayFri),
    ('sat', AppStrings.daySat),
    ('sun', AppStrings.daySun),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: 20,
                  color: AppTheme.secondaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  AppStrings.openHoursTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.secondaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final (key, dayLabel) in _dayOrder)
              if (openHours[key] != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        dayLabel,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        openHours[key]!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _AmenitiesCard extends StatelessWidget {
  const _AmenitiesCard({required this.amenities});

  final List<CourtAmenity> amenities;

  IconData _iconForAmenity(CourtAmenity amenity) => switch (amenity) {
        CourtAmenity.lights => Icons.lightbulb_outline_rounded,
        CourtAmenity.parking => Icons.local_parking_rounded,
        CourtAmenity.wc => Icons.wc_rounded,
        CourtAmenity.locker => Icons.lock_outline_rounded,
        CourtAmenity.shower => Icons.shower_outlined,
        CourtAmenity.drinks => Icons.local_drink_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.amenitiesTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTheme.secondaryColor,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final amenity in amenities)
                  CourtTag(
                    label: amenity.label,
                    icon: _iconForAmenity(amenity),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
