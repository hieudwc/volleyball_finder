import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/theme/app_spacing.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/utils/currency_formatter.dart';
import 'package:volleyball_finder/core/utils/external_launcher.dart';
import 'package:volleyball_finder/core/utils/open_hours.dart';
import 'package:volleyball_finder/core/widgets/app_button.dart';
import 'package:volleyball_finder/core/widgets/display.dart';
import 'package:volleyball_finder/core/widgets/error_view.dart';
import 'package:volleyball_finder/core/widgets/inset_group.dart';
import 'package:volleyball_finder/core/widgets/pressable.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_detail_cubit.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_detail_state.dart';
import 'package:volleyball_finder/features/courts/presentation/widgets/court_placeholder_image.dart';
import 'package:volleyball_finder/features/courts/presentation/widgets/court_ui.dart';

/// Chi tiết sân (Figma › 01 · Sân › 1.5): ảnh lớn, thông tin, nút nhanh,
/// danh sách nhóm, giờ mở cửa, tiện ích, đánh giá, thanh "Chỉ đường" cố định.
class CourtDetailScreen extends StatelessWidget {
  const CourtDetailScreen({super.key, required this.courtId});

  final String courtId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          CourtDetailCubit(courtRepository: getIt<CourtRepository>())
            ..loadCourt(courtId),
      child: BlocBuilder<CourtDetailCubit, CourtDetailState>(
        builder: (context, state) {
          final court = state.court;
          if (state.status == CourtDetailStatus.success && court != null) {
            return _CourtDetailContent(court: court);
          }
          return Scaffold(
            appBar: AppBar(
              leading: const _BackButton(),
              title: const Text(AppStrings.courtDetailTitle),
            ),
            body:
                state.status == CourtDetailStatus.failure ||
                    state.status == CourtDetailStatus.success
                ? ErrorView(
                    message: state.errorMessage ?? AppStrings.courtNotFound,
                    onRetry: () =>
                        context.read<CourtDetailCubit>().loadCourt(courtId),
                  )
                : const Center(child: CupertinoActivityIndicator(radius: 14)),
          );
        },
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(AppIcons.back, color: AppColors.primary),
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }
}

class _CourtDetailContent extends StatelessWidget {
  const _CourtDetailContent({required this.court});

  final Court court;

  static const double _heroHeight = 300;

  bool get _hasZalo => court.zalo != null && court.zalo!.trim().isNotEmpty;

  Future<void> _call(BuildContext context) async {
    final phone = court.phone?.trim();
    if (phone == null || phone.isEmpty) {
      _toast(context, AppStrings.contactUnavailable);
      return;
    }
    final ok = await launchUrl(Uri(scheme: 'tel', path: phone));
    if (!ok && context.mounted) _toast(context, AppStrings.cannotOpenPhone);
  }

  Future<void> _zalo(BuildContext context) async {
    final ok = await ExternalLauncher.openWebPage(
      'https://zalo.me/${court.zalo!.trim()}',
    );
    if (!ok && context.mounted) _toast(context, AppStrings.cannotOpenZalo);
  }

  Future<void> _share(BuildContext context) async {
    final lat = court.location.latitude;
    final lng = court.location.longitude;
    final text =
        '${court.name}\n${court.address}, ${court.district}, ${court.city}\n'
        'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) _toast(context, AppStrings.copiedCourtInfo);
  }

  Future<void> _directions(BuildContext context) async {
    final ok = await ExternalLauncher.openDirections(court.location);
    if (!ok && context.mounted) _toast(context, AppStrings.cannotOpenMaps);
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Chữ status bar màu trắng trên ảnh.
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(
          children: [
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(bottom: 110 + bottomInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CourtPlaceholderImage(
                    type: court.type,
                    height: _heroHeight,
                    markSize: 64,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Header(court: court),
                        const SizedBox(height: 28),
                        _QuickActions(
                          onCall: () => _call(context),
                          onZalo: _hasZalo ? () => _zalo(context) : null,
                          onShare: () => _share(context),
                        ),
                        const SizedBox(height: 28),
                        _InfoGroup(court: court),
                        const SizedBox(height: 28),
                        _HoursGroup(openHours: court.openHours),
                        if (court.amenities.isNotEmpty) ...[
                          const SizedBox(height: 28),
                          _Amenities(amenities: court.amenities),
                        ],
                        const SizedBox(height: 28),
                        _ReviewsSummary(
                          court: court,
                          onWrite: () =>
                              _toast(context, AppStrings.reviewsComingSoon),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Nút trên ảnh
            Positioned(
              top: topInset + 6,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  CircleIconButton(
                    icon: AppIcons.back,
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  CircleIconButton(
                    icon: AppIcons.share,
                    tooltip: AppStrings.share,
                    onPressed: () => _share(context),
                  ),
                  const SizedBox(width: 8),
                  CircleIconButton(
                    icon: AppIcons.heart,
                    tooltip: AppStrings.tabFavorites,
                    onPressed: () =>
                        _toast(context, AppStrings.favoriteComingSoon),
                  ),
                ],
              ),
            ),
            // Thanh "Chỉ đường" cố định ở đáy
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              // Nền gần đục thay cho làm mờ (nhẹ hơn khi cuộn trên máy yếu).
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.barMaterial,
                  border: Border(
                    top: BorderSide(color: AppColors.separator, width: 0.5),
                  ),
                ),
                padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomInset),
                child: AppButton(
                  label: AppStrings.directionsGoogleMaps,
                  icon: AppIcons.directions,
                  expand: true,
                  onPressed: () => _directions(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.court});

  final Court court;

  @override
  Widget build(BuildContext context) {
    final status = OpenHours.statusAt(court.openHours, DateTime.now());
    final secondary = AppTextStyles.footnote.copyWith(
      color: AppColors.secondaryLabel,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTag(
          label: '${court.type.label} · ${court.surface.label}',
          icon: court.type.icon,
          brand: true,
        ),
        const SizedBox(height: 8),
        Text(court.name, style: AppTextStyles.title1),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            RatingView(
              ratingAvg: court.ratingAvg,
              ratingCount: court.ratingCount,
              countSuffix: AppStrings.reviewsCountSuffix,
            ),
            if (status != null) ...[
              Text(
                '·',
                style: AppTextStyles.footnote.copyWith(
                  color: AppColors.tertiaryLabel,
                ),
              ),
              Text(
                status.isOpen ? AppStrings.openNow : AppStrings.closedNow,
                style: AppTextStyles.footnoteEmphasized.copyWith(
                  color: status.isOpen ? AppColors.green : AppColors.red,
                ),
              ),
              if (status.until != null)
                Text(
                  '· ${AppStrings.untilPrefix} ${status.until}',
                  style: secondary,
                )
              else if (status.opensAt != null)
                Text(
                  '· ${AppStrings.opensAtPrefix} ${status.opensAt}',
                  style: secondary,
                ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(
                AppIcons.pin,
                size: 16,
                color: AppColors.secondaryLabel,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${court.address}, ${court.district}, ${court.city}',
                style: AppTextStyles.subheadline.copyWith(
                  color: AppColors.secondaryLabel,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onCall,
    required this.onShare,
    this.onZalo,
  });

  final VoidCallback onCall;
  final VoidCallback? onZalo;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final tiles = <(String, IconData, VoidCallback)>[
      (AppStrings.callOwner, AppIcons.phone, onCall),
      if (onZalo != null) (AppStrings.zalo, AppIcons.chat, onZalo!),
      (AppStrings.share, AppIcons.share, onShare),
    ];
    return Row(
      children: [
        for (var i = 0; i < tiles.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: Pressable(
              onTap: tiles[i].$3,
              child: Container(
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
                decoration: BoxDecoration(
                  color: AppColors.secondaryGroupedBackground,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Column(
                  children: [
                    Icon(tiles[i].$2, size: 22, color: AppColors.primary),
                    const SizedBox(height: 6),
                    Text(
                      tiles[i].$1,
                      style: AppTextStyles.caption1Emphasized.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _InfoGroup extends StatelessWidget {
  const _InfoGroup({required this.court});

  final Court court;

  @override
  Widget build(BuildContext context) {
    return InsetGroup(
      header: AppStrings.courtInfoTitle,
      dividerInset: 57,
      children: [
        ListRowTile(
          icon: AppIcons.price,
          title: AppStrings.priceLabel,
          value:
              '${CurrencyFormatter.formatPriceRange(court.priceMin, court.priceMax)}${AppStrings.perHourSuffix}',
        ),
        ListRowTile(
          icon: AppIcons.courtCount,
          title: AppStrings.courtCountLabel,
          value: '${court.courtCount} ${AppStrings.courtUnit}',
        ),
        ListRowTile(
          icon: AppIcons.surface,
          title: AppStrings.surfaceLabel,
          value: court.surface.label,
        ),
        ListRowTile(
          icon: court.type.icon,
          title: AppStrings.typeLabel,
          value: court.type.label,
        ),
      ],
    );
  }
}

class _HoursGroup extends StatelessWidget {
  const _HoursGroup({required this.openHours});

  final Map<String, String> openHours;

  @override
  Widget build(BuildContext context) {
    final today = OpenHours.dayKeyOf(DateTime.now());
    final groups = OpenHours.group(openHours);
    return InsetGroup(
      header: AppStrings.openHoursTitle,
      headerTrailing: Text(
        '${AppStrings.todayPrefix} ${OpenHours.dayLabel(today)}',
        style: AppTextStyles.footnoteEmphasized.copyWith(
          color: AppColors.primary,
        ),
      ),
      children: [
        for (final g in groups)
          ListRowTile(
            title: g.label,
            value: g.hours ?? AppStrings.noHoursData,
            emphasized: g.contains(today),
          ),
      ],
    );
  }
}

class _Amenities extends StatelessWidget {
  const _Amenities({required this.amenities});

  final List<CourtAmenity> amenities;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(AppStrings.amenitiesTitle),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.secondaryGroupedBackground,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = constraints.maxWidth / 3;
              return Wrap(
                runSpacing: 18,
                children: [
                  for (final a in amenities)
                    SizedBox(
                      width: itemWidth,
                      child: Column(
                        children: [
                          IconCircle(icon: a.icon, size: 40),
                          const SizedBox(height: 6),
                          Text(
                            a.label,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.caption1,
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ReviewsSummary extends StatelessWidget {
  const _ReviewsSummary({required this.court, required this.onWrite});

  final Court court;
  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) {
    final full = court.ratingAvg.round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(AppStrings.reviewsTitle),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.secondaryGroupedBackground,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            children: [
              Text(
                court.ratingCount == 0
                    ? '–'
                    : court.ratingAvg.toStringAsFixed(1),
                style: AppTextStyles.largeTitle,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 1; i <= 5; i++)
                          Icon(
                            i <= full ? AppIcons.starFill : AppIcons.star,
                            size: 15,
                            color: i <= full
                                ? AppColors.yellow
                                : AppColors.tertiaryLabel,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      court.ratingCount == 0
                          ? AppStrings.noReviewsYet
                          : '${court.ratingCount} ${AppStrings.reviewsCountSuffix}',
                      style: AppTextStyles.footnote.copyWith(
                        color: AppColors.secondaryLabel,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Co lại (cắt chữ) khi cỡ chữ hệ thống lớn, tránh tràn hàng.
              Flexible(
                child: AppButton(
                  label: AppStrings.writeReview,
                  icon: AppIcons.star,
                  style: AppButtonStyle.tinted,
                  size: AppButtonSize.medium,
                  onPressed: onWrite,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
