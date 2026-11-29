import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/app/theme.dart';
import 'package:volleyball_finder/core/config/map_tile_config.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/services/location_service.dart';
import 'package:volleyball_finder/core/utils/currency_formatter.dart';
import 'package:volleyball_finder/core/utils/distance_utils.dart';
import 'package:volleyball_finder/core/utils/external_launcher.dart';
import 'package:volleyball_finder/core/widgets/error_view.dart';
import 'package:volleyball_finder/core/widgets/location_failure_snackbar.dart';
import 'package:volleyball_finder/core/widgets/rating_stars.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_map_cubit.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_map_state.dart';

/// Màn hình bản đồ các sân bóng chuyền (OpenStreetMap qua `flutter_map`).
class CourtMapScreen extends StatelessWidget {
  const CourtMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CourtMapCubit(
        courtRepository: getIt<CourtRepository>(),
        locationService: getIt<LocationService>(),
      )..initialize(),
      child: const _CourtMapView(),
    );
  }
}

class _CourtMapView extends StatefulWidget {
  const _CourtMapView();

  @override
  State<_CourtMapView> createState() => _CourtMapViewState();
}

class _CourtMapViewState extends State<_CourtMapView> {
  /// Trung tâm Hà Nội, dùng khi chưa có sân nào để căn bản đồ.
  static const _defaultCenter = LatLng(21.0285, 105.8542);

  static final _tileConfig = MapTileConfig.fromEnvironment();
  static const _userAgentPackageName = 'com.volleyballfinder.volleyball_finder';

  final MapController _mapController = MapController();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _locateMe() async {
    final location = await context.read<CourtMapCubit>().locateMe();
    if (location == null || !mounted) return;
    _mapController.move(LatLng(location.latitude, location.longitude), 15);
  }

  void _showCourtPreview(Court court, double? distanceMeters) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => _CourtPreviewSheet(
        court: court,
        distanceText: distanceMeters == null
            ? null
            : DistanceUtils.format(distanceMeters),
        onViewDetail: () {
          Navigator.of(sheetContext).pop();
          context.push('/courts/${court.id}');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CourtMapCubit, CourtMapState>(
      listenWhen: (prev, curr) =>
          prev.locationFailure != curr.locationFailure &&
          curr.locationFailure != null,
      listener: (context, state) =>
          showLocationFailureSnackBar(context, state.locationFailure!),
      child: Scaffold(
        appBar: AppBar(title: const Text(AppStrings.tabMap)),
        floatingActionButton: BlocBuilder<CourtMapCubit, CourtMapState>(
          buildWhen: (prev, curr) =>
              prev.isLocating != curr.isLocating || prev.status != curr.status,
          builder: (context, state) {
            if (state.status != CourtMapStatus.success) {
              return const SizedBox.shrink();
            }
            return FloatingActionButton(
              tooltip: AppStrings.myLocation,
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.secondaryColor,
              onPressed: state.isLocating ? null : _locateMe,
              child: state.isLocating
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : const Icon(Icons.my_location_rounded),
            );
          },
        ),
        body: BlocBuilder<CourtMapCubit, CourtMapState>(
          builder: (context, state) {
            switch (state.status) {
              case CourtMapStatus.initial:
              case CourtMapStatus.loading:
                return const Center(child: CircularProgressIndicator());
              case CourtMapStatus.failure:
                return ErrorView(
                  message: state.errorMessage ?? AppStrings.genericError,
                  onRetry: () => context.read<CourtMapCubit>().loadCourts(),
                );
              case CourtMapStatus.success:
                return _buildMap(state);
            }
          },
        ),
      ),
    );
  }

  Widget _buildMap(CourtMapState state) {
    final courtPoints = [
      for (final court in state.courts)
        LatLng(court.location.latitude, court.location.longitude),
    ];
    final userLocation = state.userLocation;

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _defaultCenter,
        initialZoom: 12,
        // Căn bản đồ để thấy hết các sân khi mở màn hình.
        initialCameraFit: courtPoints.isEmpty
            ? null
            : CameraFit.coordinates(
                coordinates: courtPoints,
                padding: const EdgeInsets.all(56),
                maxZoom: 15,
              ),
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: _tileConfig.urlTemplate,
          fallbackUrl: _tileConfig.fallbackUrl,
          retinaMode:
              _tileConfig.supportsRetina && RetinaMode.isHighDensity(context),
          userAgentPackageName: _userAgentPackageName,
        ),
        MarkerLayer(
          markers: [
            if (userLocation != null)
              Marker(
                point: LatLng(userLocation.latitude, userLocation.longitude),
                width: 22,
                height: 22,
                child: const _UserLocationDot(),
              ),
            for (final court in state.courts)
              Marker(
                point: LatLng(
                  court.location.latitude,
                  court.location.longitude,
                ),
                width: 44,
                height: 44,
                // Đáy ghim nằm đúng tọa độ sân.
                alignment: Alignment.topCenter,
                child: _CourtPin(
                  court: court,
                  onTap: () =>
                      _showCourtPreview(court, state.distanceTo(court)),
                ),
              ),
          ],
        ),
        SimpleAttributionWidget(
          source: Text(_tileConfig.attribution),
          onTap: () => ExternalLauncher.openWebPage(_tileConfig.attributionUrl),
          alignment: Alignment.bottomLeft,
        ),
      ],
    );
  }
}

class _CourtPin extends StatelessWidget {
  const _CourtPin({required this.court, required this.onTap});

  final Court court;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: court.name,
      child: GestureDetector(
        onTap: onTap,
        child: const Icon(
          Icons.location_on,
          size: 44,
          color: AppTheme.primaryColor,
          shadows: [
            Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
      ),
    );
  }
}

class _UserLocationDot extends StatelessWidget {
  const _UserLocationDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E88E5),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
      ),
    );
  }
}

class _CourtPreviewSheet extends StatelessWidget {
  const _CourtPreviewSheet({
    required this.court,
    required this.onViewDetail,
    this.distanceText,
  });

  final Court court;
  final String? distanceText;
  final VoidCallback onViewDetail;

  Future<void> _openDirections(BuildContext context) async {
    final opened = await ExternalLauncher.openDirections(court.location);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppStrings.cannotOpenMaps)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    court.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                RatingStars(
                  ratingAvg: court.ratingAvg,
                  ratingCount: court.ratingCount,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${court.address}, ${court.district}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  CurrencyFormatter.formatPriceRange(
                    court.priceMin,
                    court.priceMax,
                  ),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  AppStrings.perHourSuffix,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (distanceText != null) ...[
                  const Spacer(),
                  const Icon(
                    Icons.near_me_rounded,
                    size: 16,
                    color: AppTheme.secondaryColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${AppStrings.distanceFromYou} $distanceText',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onViewDetail,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.secondaryColor,
                      side: const BorderSide(color: AppTheme.secondaryColor),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(AppStrings.viewDetail),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _openDirections(context),
                    icon: const Icon(Icons.directions_rounded),
                    label: const Text(AppStrings.directions),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
