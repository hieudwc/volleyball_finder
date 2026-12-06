import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/services/location_service.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/theme/app_spacing.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/utils/distance_utils.dart';
import 'package:volleyball_finder/core/widgets/app_chip.dart';
import 'package:volleyball_finder/core/widgets/app_search_field.dart';
import 'package:volleyball_finder/core/widgets/display.dart';
import 'package:volleyball_finder/core/widgets/empty_view.dart';
import 'package:volleyball_finder/core/widgets/error_view.dart';
import 'package:volleyball_finder/core/widgets/location_failure_snackbar.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_list_cubit.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_list_state.dart';
import 'package:volleyball_finder/features/courts/presentation/widgets/court_card.dart';

/// Danh sách sân (Figma › 01 · Sân › 1.1–1.4): tiêu đề lớn, ô tìm kiếm,
/// chip lọc, card sân; có trạng thái đang tải, rỗng, lỗi.
class CourtListScreen extends StatelessWidget {
  const CourtListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CourtListCubit(
        courtRepository: getIt<CourtRepository>(),
        locationService: getIt<LocationService>(),
      )..initialize(),
      child: const _CourtListView(),
    );
  }
}

class _CourtListView extends StatefulWidget {
  const _CourtListView();

  @override
  State<_CourtListView> createState() => _CourtListViewState();
}

class _CourtListViewState extends State<_CourtListView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFavoriteComingSoon() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(AppStrings.favoriteComingSoon),
          duration: Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CourtListCubit>();
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return MultiBlocListener(
      listeners: [
        BlocListener<CourtListCubit, CourtListState>(
          // Lỗi khi đã có dữ liệu cũ: giữ danh sách, báo bằng SnackBar.
          listenWhen: (prev, curr) =>
              prev.status != curr.status &&
              curr.status == CourtListStatus.failure &&
              curr.courts.isNotEmpty,
          listener: (context, state) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage ?? AppStrings.genericError),
                  action: SnackBarAction(
                    label: AppStrings.retry,
                    onPressed: () =>
                        context.read<CourtListCubit>().loadCourts(),
                  ),
                ),
              );
          },
        ),
        BlocListener<CourtListCubit, CourtListState>(
          listenWhen: (prev, curr) =>
              prev.locationFailure != curr.locationFailure &&
              curr.locationFailure != null,
          listener: (context, state) =>
              showLocationFailureSnackBar(context, state.locationFailure!),
        ),
      ],
      child: Scaffold(
        // Bàn phím phủ lên nội dung thay vì đẩy lên (tránh ép layout).
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          bottom: false,
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              CupertinoSliverRefreshControl(onRefresh: cubit.loadCourts),
              const SliverToBoxAdapter(
                child: LargeTitleHeader(title: AppStrings.courtListTitle),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screen,
                  ),
                  child: AppSearchField(
                    controller: _searchController,
                    hintText: AppStrings.searchHint,
                    onChanged: cubit.searchChanged,
                    // Nút X: xóa và tải lại ngay, không debounce.
                    onClear: cubit.clearSearch,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: _FilterBar()),
              BlocBuilder<CourtListCubit, CourtListState>(
                builder: (context, state) =>
                    _buildBody(context, state, bottomInset),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    CourtListState state,
    double bottomInset,
  ) {
    final cubit = context.read<CourtListCubit>();
    final isLoading =
        state.status == CourtListStatus.loading ||
        state.status == CourtListStatus.initial;
    final courts = state.visibleCourts;

    if (isLoading && courts.isEmpty) {
      return SliverPadding(
        padding: EdgeInsets.fromLTRB(16, 14, 16, bottomInset + 16),
        sliver: SliverList.separated(
          itemCount: 2,
          separatorBuilder: (_, _) => const SizedBox(height: 16),
          itemBuilder: (_, _) => const _SkeletonCard(),
        ),
      );
    }
    if (state.status == CourtListStatus.failure && courts.isEmpty) {
      return SliverFillRemaining(
        // true: không đo trước chiều cao con (EmptyView/ErrorView dùng
        // LayoutBuilder, vốn không hỗ trợ đo trước → lỗi trắng màn hình).
        hasScrollBody: true,
        child: ErrorView(
          message: state.errorMessage ?? AppStrings.genericError,
          onRetry: cubit.loadCourts,
        ),
      );
    }
    if (courts.isEmpty) {
      return SliverFillRemaining(
        // true: không đo trước chiều cao con (EmptyView/ErrorView dùng
        // LayoutBuilder, vốn không hỗ trợ đo trước → lỗi trắng màn hình).
        hasScrollBody: true,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: EmptyView(
            title: AppStrings.emptyCourtsTitle,
            subtitle: AppStrings.emptyCourtsSubtitle,
            actionLabel: state.filter.hasActiveFilter
                ? AppStrings.resetFilter
                : null,
            onAction: state.filter.hasActiveFilter
                ? () {
                    _searchController.clear();
                    cubit.clearFilters();
                  }
                : null,
          ),
        ),
      );
    }

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 16),
      sliver: SliverList.list(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _resultSummary(state, courts.length),
                    style: AppTextStyles.footnote.copyWith(
                      color: AppColors.secondaryLabel,
                    ),
                  ),
                ),
                if (isLoading)
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),
          for (final court in courts) ...[
            CourtCard(
              court: court,
              distanceText: state.distanceTo(court) == null
                  ? null
                  : DistanceUtils.format(state.distanceTo(court)!),
              onTap: () => context.push('/courts/${court.id}'),
              onFavoriteTap: _showFavoriteComingSoon,
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  String _resultSummary(CourtListState state, int count) {
    final query = state.filter.query.trim();
    final head = query.isEmpty
        ? '$count ${AppStrings.courtUnit}'
        : '$count ${AppStrings.courtUnit} ${AppStrings.matching} “$query”';
    final sort = state.sortByDistance && state.userLocation != null
        ? AppStrings.sortedByDistance
        : AppStrings.sortedByRating;
    return '$head · $sort';
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourtListCubit, CourtListState>(
      buildWhen: (prev, curr) =>
          prev.filter.type != curr.filter.type ||
          prev.sortByDistance != curr.sortByDistance ||
          prev.isLocating != curr.isLocating,
      builder: (context, state) {
        final cubit = context.read<CourtListCubit>();
        final types = <(CourtType?, String)>[
          (null, AppStrings.filterAll),
          (CourtType.indoor, AppStrings.filterIndoor),
          (CourtType.outdoor, AppStrings.filterOutdoor),
          (CourtType.beach, AppStrings.filterBeach),
        ];
        return SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            children: [
              AppChip(
                label: AppStrings.filterNearMe,
                selected: state.sortByDistance,
                icon: AppIcons.nearMe,
                leading: state.isLocating
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
                onTap: cubit.toggleNearMe,
              ),
              for (final (type, label) in types) ...[
                const SizedBox(width: 8),
                AppChip(
                  label: label,
                  selected: state.filter.type == type,
                  onTap: () => cubit.filterByType(type),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: const ColoredBox(
        color: AppColors.secondaryGroupedBackground,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(height: 168, radius: 0, width: double.infinity),
            Padding(
              padding: EdgeInsets.fromLTRB(14, 14, 14, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 220, height: 16),
                  SizedBox(height: 10),
                  SkeletonBox(width: 280, height: 12),
                  SizedBox(height: 10),
                  SkeletonBox(width: 160, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
