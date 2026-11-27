import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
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
      )..loadCourts(),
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
    return BlocListener<CourtListCubit, CourtListState>(
      // Chỉ hiện SnackBar lỗi khi đã có dữ liệu cũ (tránh trùng với ErrorView)
      listenWhen: (prev, curr) =>
          curr.status == CourtListStatus.failure && curr.courts.isNotEmpty,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? AppStrings.genericError),
              action: SnackBarAction(
                label: AppStrings.retry,
                onPressed: () => context.read<CourtListCubit>().loadCourts(),
              ),
            ),
          );
      },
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
            Expanded(child: _CourtListBody(searchController: _searchController)),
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
        final isLoading = state.status == CourtListStatus.loading ||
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
        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: () => context.read<CourtListCubit>().loadCourts(),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                itemCount: state.courts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final court = state.courts[index];
                  return CourtCard(
                    court: court,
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
      buildWhen: (prev, curr) => prev.filter.type != curr.filter.type,
      builder: (context, state) {
        final selectedType = state.filter.type;
        final items = <(CourtType?, String)>[
          (null, AppStrings.filterAll),
          (CourtType.indoor, AppStrings.filterIndoor),
          (CourtType.outdoor, AppStrings.filterOutdoor),
          (CourtType.beach, AppStrings.filterBeach),
        ];

        return SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final (type, label) = items[index];
              final isSelected = selectedType == type;
              return FilterChip(
                label: Text(label),
                selected: isSelected,
                onSelected: (_) =>
                    context.read<CourtListCubit>().filterByType(type),
              );
            },
          ),
        );
      },
    );
  }
}
