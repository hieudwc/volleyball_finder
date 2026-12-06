import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart' show LatLng;
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/config/map_tile_config.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/services/location_service.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/theme/app_spacing.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/utils/currency_formatter.dart';
import 'package:volleyball_finder/core/utils/distance_utils.dart';
import 'package:volleyball_finder/core/utils/external_launcher.dart';
import 'package:volleyball_finder/core/utils/open_hours.dart';
import 'package:volleyball_finder/core/widgets/app_button.dart';
import 'package:volleyball_finder/core/widgets/app_chip.dart';
import 'package:volleyball_finder/core/widgets/app_search_field.dart';
import 'package:volleyball_finder/core/widgets/display.dart';
import 'package:volleyball_finder/core/widgets/error_view.dart';
import 'package:volleyball_finder/core/widgets/location_failure_snackbar.dart';
import 'package:volleyball_finder/core/widgets/pressable.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_map_cubit.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_map_state.dart';
import 'package:volleyball_finder/features/courts/presentation/widgets/court_ui.dart';

/// Bản đồ sân (Figma › 02 · Bản đồ › 2.1–2.3): ô tìm kiếm nổi, chip lọc,
/// ghim sân, nút vị trí, thẻ xem nhanh và banner khi chưa có quyền vị trí.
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
  final TextEditingController _searchController = TextEditingController();
  String? _selectedId;

  @override
  void dispose() {
    _mapController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _locateMe() async {
    final location = await context.read<CourtMapCubit>().locateMe();
    if (location == null || !mounted) return;
    _mapController.move(LatLng(location.latitude, location.longitude), 15);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: BlocBuilder<CourtMapCubit, CourtMapState>(
        builder: (context, state) {
          switch (state.status) {
            case CourtMapStatus.initial:
            case CourtMapStatus.loading:
              return const Center(
                child: CupertinoActivityIndicator(radius: 14),
              );
            case CourtMapStatus.failure:
              return ErrorView(
                message: state.errorMessage ?? AppStrings.genericError,
                onRetry: () => context.read<CourtMapCubit>().loadCourts(),
              );
            case CourtMapStatus.success:
              return _buildContent(state);
          }
        },
      ),
    );
  }

  Widget _buildContent(CourtMapState state) {
    final cubit = context.read<CourtMapCubit>();
    final courts = state.visibleCourts;
    final selected = courts.where((c) => c.id == _selectedId).firstOrNull;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final failure = state.locationFailure;

    return Stack(
      children: [
        _buildMap(state, courts),
        // Thanh trên: tìm kiếm + chip lọc + nút vị trí
        SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: AppSearchField(
                  controller: _searchController,
                  hintText: AppStrings.mapSearchHint,
                  floating: true,
                  onChanged: cubit.searchChanged,
                  onClear: () => cubit.searchChanged(''),
                ),
              ),
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  children: [
                    for (final (type, label) in <(CourtType?, String)>[
                      (null, AppStrings.filterAll),
                      (CourtType.indoor, AppStrings.filterIndoor),
                      (CourtType.outdoor, AppStrings.filterOutdoor),
                      (CourtType.beach, AppStrings.filterBeach),
                    ]) ...[
                      AppChip(
                        label: label,
                        selected: state.filter.type == type,
                        elevated: true,
                        onTap: () => cubit.filterByType(type),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 16, top: 4),
                  child: _LocateButton(
                    busy: state.isLocating,
                    hasLocation: state.userLocation != null,
                    onPressed: _locateMe,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Phần dưới: ghi nguồn bản đồ + banner/thẻ xem nhanh
        Positioned(
          left: 0,
          right: 0,
          bottom: bottomInset,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected == null) _Attribution(config: _tileConfig),
              if (failure != null && selected == null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: _LocationBanner(
                    failure: failure,
                    onAction: () {
                      final service = getIt<LocationService>();
                      switch (failure) {
                        case LocationFailure.serviceDisabled:
                          service.openLocationSettings();
                        case LocationFailure.permissionDeniedForever:
                          service.openAppSettings();
                        case LocationFailure.permissionDenied:
                        case LocationFailure.unavailable:
                          _locateMe();
                      }
                    },
                    onDismiss: cubit.dismissLocationFailure,
                  ),
                ),
              if (selected != null)
                _CourtPreviewSheet(
                  court: selected,
                  distanceText: state.distanceTo(selected) == null
                      ? null
                      : DistanceUtils.format(state.distanceTo(selected)!),
                  onClose: () => setState(() => _selectedId = null),
                  onViewDetail: () => context.push('/courts/${selected.id}'),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMap(CourtMapState state, List<Court> courts) {
    final points = [
      for (final c in state.courts)
        LatLng(c.location.latitude, c.location.longitude),
    ];
    final user = state.userLocation;
    final markers = <Marker>[
      if (user != null)
        Marker(
          point: LatLng(user.latitude, user.longitude),
          width: 64,
          height: 64,
          child: const _UserLocationDot(),
        ),
    ];
    for (final court in courts) {
      final isSelected = court.id == _selectedId;
      final d = isSelected ? 48.0 : 36.0;
      markers.add(
        Marker(
          point: LatLng(court.location.latitude, court.location.longitude),
          width: d,
          height: d + 8,
          // Đáy ghim nằm đúng tọa độ sân.
          alignment: Alignment.topCenter,
          child: _CourtPin(
            court: court,
            selected: isSelected,
            onTap: () => setState(() => _selectedId = court.id),
          ),
        ),
      );
    }
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _defaultCenter,
        initialZoom: 12,
        // Căn bản đồ để thấy hết các sân khi mở màn hình.
        initialCameraFit: points.isEmpty
            ? null
            : CameraFit.coordinates(
                coordinates: points,
                padding: const EdgeInsets.fromLTRB(56, 200, 56, 140),
                maxZoom: 15,
              ),
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
        onTap: (_, _) {
          if (_selectedId != null) setState(() => _selectedId = null);
        },
      ),
      children: [
        TileLayer(
          urlTemplate: _tileConfig.urlTemplate,
          fallbackUrl: _tileConfig.fallbackUrl,
          retinaMode:
              _tileConfig.supportsRetina && RetinaMode.isHighDensity(context),
          userAgentPackageName: _userAgentPackageName,
        ),
        MarkerLayer(markers: markers),
      ],
    );
  }
}

/// Ghim sân: hình tròn cam viền trắng + mũi nhọn (Figma › Map/Court Pin).
class _CourtPin extends StatelessWidget {
  const _CourtPin({
    required this.court,
    required this.selected,
    required this.onTap,
  });

  final Court court;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final d = selected ? 48.0 : 36.0;
    return Semantics(
      button: true,
      label: court.name,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: d,
              height: d,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.onPrimary,
                  width: selected ? 3 : 2.5,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x38000000),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                AppIcons.courtsFill,
                size: d * 0.52,
                color: AppColors.onPrimary,
              ),
            ),
            CustomPaint(size: const Size(12, 8), painter: _PinTipPainter()),
          ],
        ),
      ),
    );
  }
}

class _PinTipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = AppColors.primary);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Chấm xanh vị trí người dùng có quầng sáng (Figma › Map/User Location).
class _UserLocationDot extends StatelessWidget {
  const _UserLocationDot();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.blue.withValues(alpha: 0.16),
            shape: BoxShape.circle,
          ),
        ),
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: AppColors.blue,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.onPrimary, width: 3),
            boxShadow: const [
              BoxShadow(color: Color(0x40000000), blurRadius: 4),
            ],
          ),
        ),
      ],
    );
  }
}

/// Nút "Vị trí của tôi" nổi (Figma › Map/Control Stack).
class _LocateButton extends StatelessWidget {
  const _LocateButton({
    required this.busy,
    required this.hasLocation,
    required this.onPressed,
  });

  final bool busy;
  final bool hasLocation;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: busy ? null : onPressed,
      semanticLabel: AppStrings.myLocation,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.elevatedBackground,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: const [
            BoxShadow(
              color: Color(0x24000000),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: busy
            ? const CupertinoActivityIndicator()
            : Icon(
                hasLocation ? AppIcons.nearMeFill : AppIcons.nearMe,
                size: 21,
                color: AppColors.primary,
              ),
      ),
    );
  }
}

/// Dòng ghi nguồn bản đồ (bắt buộc theo giấy phép tile).
class _Attribution extends StatelessWidget {
  const _Attribution({required this.config});

  final MapTileConfig config;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        child: GestureDetector(
          onTap: () => ExternalLauncher.openWebPage(config.attributionUrl),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xBFFFFFFF),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '© ${config.attribution}',
              style: AppTextStyles.caption2.copyWith(
                color: AppColors.secondaryLabel,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Banner khi không lấy được vị trí (Figma › 2.3).
class _LocationBanner extends StatelessWidget {
  const _LocationBanner({
    required this.failure,
    required this.onAction,
    required this.onDismiss,
  });

  final LocationFailure failure;
  final VoidCallback onAction;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final opensSettings =
        failure == LocationFailure.serviceDisabled ||
        failure == LocationFailure.permissionDeniedForever;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
      decoration: BoxDecoration(
        color: AppColors.elevatedBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: const [
          BoxShadow(
            color: Color(0x29000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const IconCircle(icon: AppIcons.nearMe, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.locationOffTitle,
                  style: AppTextStyles.subheadlineEmphasized,
                ),
                const SizedBox(height: 2),
                Text(
                  failure.message,
                  style: AppTextStyles.footnote.copyWith(
                    color: AppColors.secondaryLabel,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AppButton(
            label: opensSettings ? AppStrings.openSettings : AppStrings.retry,
            style: AppButtonStyle.tinted,
            size: AppButtonSize.medium,
            onPressed: onAction,
          ),
          IconButton(
            onPressed: onDismiss,
            icon: const Icon(
              AppIcons.close,
              size: 16,
              color: AppColors.secondaryLabel,
            ),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          ),
        ],
      ),
    );
  }
}

/// Thẻ xem nhanh khi chọn một ghim (Figma › 2.2).
class _CourtPreviewSheet extends StatelessWidget {
  const _CourtPreviewSheet({
    required this.court,
    required this.onClose,
    required this.onViewDetail,
    this.distanceText,
  });

  final Court court;
  final String? distanceText;
  final VoidCallback onClose;
  final VoidCallback onViewDetail;

  Future<void> _directions(BuildContext context) async {
    final ok = await ExternalLauncher.openDirections(court.location);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppStrings.cannotOpenMaps)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = OpenHours.statusAt(court.openHours, DateTime.now());
    final secondary = AppTextStyles.subheadline.copyWith(
      color: AppColors.secondaryLabel,
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: const BoxDecoration(
        color: AppColors.elevatedBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 16,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              width: 36,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.tertiaryLabel,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(court.name, style: AppTextStyles.title3),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        AppTag(
                          label: court.type.label,
                          icon: court.type.icon,
                          brand: true,
                        ),
                        RatingView(
                          ratingAvg: court.ratingAvg,
                          ratingCount: court.ratingCount,
                        ),
                        if (distanceText != null)
                          Text(
                            '· $distanceText',
                            style: AppTextStyles.footnote.copyWith(
                              color: AppColors.secondaryLabel,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Pressable(
                onTap: onClose,
                semanticLabel: MaterialLocalizations.of(
                  context,
                ).closeButtonTooltip,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    color: AppColors.tertiaryFill,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    AppIcons.close,
                    size: 14,
                    color: AppColors.secondaryLabel,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _InfoLine(
            icon: AppIcons.pin,
            child: Text(
              '${court.address}, ${court.district}',
              style: secondary,
            ),
          ),
          const SizedBox(height: 6),
          _InfoLine(
            icon: AppIcons.price,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: CurrencyFormatter.formatPriceRange(
                      court.priceMin,
                      court.priceMax,
                    ),
                    style: AppTextStyles.subheadlineEmphasized.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  TextSpan(
                    text: AppStrings.perHourSuffix,
                    style: AppTextStyles.footnote.copyWith(
                      color: AppColors.secondaryLabel,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (status != null) ...[
            const SizedBox(height: 6),
            _InfoLine(
              icon: AppIcons.clock,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: status.isOpen
                          ? AppStrings.openNow
                          : AppStrings.closedNow,
                      style: AppTextStyles.subheadlineEmphasized.copyWith(
                        color: status.isOpen ? AppColors.green : AppColors.red,
                      ),
                    ),
                    if (status.until != null)
                      TextSpan(
                        text: ' · ${AppStrings.untilPrefix} ${status.until}',
                        style: secondary,
                      )
                    else if (status.opensAt != null)
                      TextSpan(
                        text:
                            ' · ${AppStrings.opensAtPrefix} ${status.opensAt}',
                        style: secondary,
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: AppStrings.viewDetail,
                  style: AppButtonStyle.gray,
                  expand: true,
                  onPressed: onViewDetail,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: AppStrings.directions,
                  icon: AppIcons.directions,
                  expand: true,
                  onPressed: () => _directions(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.child});

  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.secondaryLabel),
        const SizedBox(width: 6),
        Expanded(child: child),
      ],
    );
  }
}
