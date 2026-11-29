import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/services/location_service.dart';
import 'package:volleyball_finder/core/utils/distance_utils.dart';
import 'package:volleyball_finder/core/widgets/location_failure_snackbar.dart';
import 'package:volleyball_finder/core/widgets/empty_view.dart';
import 'package:volleyball_finder/core/widgets/error_view.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_list_cubit.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_list_state.dart';
import 'package:volleyball_finder/features/courts/presentation/widgets/court_card.dart';

/// Màn hình danh sách sân bóng chuyền kèm tìm kiếm và lọc theo loại sân.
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

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<CourtListCubit, CourtListState>(
          // Chỉ hiện SnackBar lỗi khi đã có dữ liệu cũ (tránh trùng với
          // ErrorView), và chỉ một lần khi vừa chuyển sang lỗi.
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
        appBar: AppBar(title: const Text(AppStrings.courtListTitle)),
        // Tắt resize để bàn phím overlay thay vì đẩy nội dung lên,
        // tránh overflow vì Column + Expanded bị ép quá nhỏ.
        resizeToAvoidBottomInset: false,
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: BlocBuilder<CourtListCubit, CourtListState>(
                buildWhen: (prev, curr) =>
                    prev.filter.query != curr.filter.query,
                builder: (context, state) {
                  return TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onChanged: context.read<CourtListCubit>().searchChanged,
                    decoration: InputDecoration(
                      hintText: AppStrings.searchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: state.filter.query.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                // Nút X: xóa và tải ngay, không debounce
                                context.read<CourtListCubit>().clearSearch();
                              },
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
            _CourtTypeFilterBar(),
            Expanded(
              child: _CourtListBody(searchController: _searchController),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourtListBody extends StatelessWidget {
  const _CourtListBody({required this.searchController});

  final TextEditingController searchController;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourtListCubit, CourtListState>(
      builder: (context, state) {
        final isLoading =
            state.status == CourtListStatus.loading ||
            state.status == CourtListStatus.initial;
        final hasCourts = state.courts.isNotEmpty;
        final hasError = state.status == CourtListStatus.failure;

        // Toàn màn hình loading chỉ khi chưa có dữ liệu
        if (isLoading && !hasCourts) {
          return const Center(child: CircularProgressIndicator());
        }

        // Toàn màn hình lỗi chỉ khi không có dữ liệu cũ
        if (hasError && !hasCourts) {
          return ErrorView(
            message: state.errorMessage ?? AppStrings.genericError,
            onRetry: () => context.read<CourtListCubit>().loadCourts(),
          );
        }

        // Danh sách rỗng sau khi tải xong
        if (state.status == CourtListStatus.success && !hasCourts) {
          return EmptyView(
            title: AppStrings.emptyCourtsTitle,
            subtitle: AppStrings.emptyCourtsSubtitle,
            actionLabel: state.filter.hasActiveFilter
                ? AppStrings.resetFilter
                : null,
            onAction: state.filter.hasActiveFilter
                ? () {
                    searchController.clear();
                    context.read<CourtListCubit>().clearFilters();
                  }
                : null,
          );
        }

        // Có dữ liệu: hiện danh sách + LinearProgressIndicator mỏng khi reload
        final courts = state.visibleCourts;
        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: () => context.read<CourtListCubit>().loadCourts(),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                itemCount: courts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final court = courts[index];
                  final distance = state.distanceTo(court);
                  return CourtCard(
                    court: court,
                    distanceText: distance == null
                        ? null
                        : DistanceUtils.format(distance),
                    onTap: () => context.push('/courts/${court.id}'),
                    onFavoriteTap: () {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text(AppStrings.favoriteComingSoon),
                            duration: Duration(seconds: 2),
                          ),
                        );
                    },
                  );
                },
              ),
            ),
            // LinearProgressIndicator mỏng trên đầu danh sách khi tải lại
            if (isLoading && hasCourts)
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: LinearProgressIndicator(minHeight: 3),
              ),
          ],
        );
      },
    );
  }
}

class _CourtTypeFilterBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourtListCubit, CourtListState>(
      buildWhen: (prev, curr) =>
          prev.filter.type != curr.filter.type ||
          prev.sortByDistance != curr.sortByDistance ||
          prev.isLocating != curr.isLocating,
      builder: (context, state) {
        final cubit = context.read<CourtListCubit>();
        final selectedType = state.filter.type;
        final items = <(CourtType?, String)>[
          (null, AppStrings.filterAll),
          (CourtType.indoor, AppStrings.filterIndoor),
          (CourtType.outdoor, AppStrings.filterOutdoor),
          (CourtType.beach, AppStrings.filterBeach),
        ];

        return SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            children: [
              FilterChip(
                avatar: state.isLocating
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        Icons.near_me_rounded,
                        size: 18,
                        color: state.sortByDistance
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                showCheckmark: false,
                label: const Text(AppStrings.filterNearMe),
                selected: state.sortByDistance,
                onSelected: (_) => cubit.toggleNearMe(),
              ),
              for (final (type, label) in items) ...[
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(label),
                  selected: selectedType == type,
                  onSelected: (_) => cubit.filterByType(type),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
