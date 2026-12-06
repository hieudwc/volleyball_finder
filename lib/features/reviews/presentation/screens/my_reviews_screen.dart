import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/widgets/empty_view.dart';
import 'package:volleyball_finder/core/widgets/error_view.dart';
import 'package:volleyball_finder/features/auth/domain/auth_repository.dart';
import 'package:volleyball_finder/features/reviews/domain/review_repository.dart';
import 'package:volleyball_finder/features/reviews/presentation/cubit/my_reviews_cubit.dart';
import 'package:volleyball_finder/features/reviews/presentation/widgets/review_tile.dart';

/// "Đánh giá của tôi" (mở từ trang Cá nhân): bấm vào để tới sân.
class MyReviewsScreen extends StatelessWidget {
  const MyReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = getIt<AuthRepository>().currentUser?.uid;
    return Scaffold(
      backgroundColor: AppColors.groupedBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(AppIcons.back, color: AppColors.primary),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(AppStrings.myReviews),
      ),
      body: uid == null
          ? const SizedBox.shrink()
          : BlocProvider(
              create: (_) => MyReviewsCubit(
                reviewRepository: getIt<ReviewRepository>(),
                userId: uid,
              )..load(),
              child: const _MyReviewsBody(),
            ),
    );
  }
}

class _MyReviewsBody extends StatelessWidget {
  const _MyReviewsBody();

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return BlocBuilder<MyReviewsCubit, MyReviewsState>(
      builder: (context, state) {
        final cubit = context.read<MyReviewsCubit>();
        if (state.reviews.isEmpty) {
          switch (state.status) {
            case MyReviewsStatus.loading:
              return const Center(
                child: CupertinoActivityIndicator(radius: 14),
              );
            case MyReviewsStatus.failure:
              return ErrorView(
                message: AppStrings.reviewsLoadError,
                onRetry: cubit.load,
              );
            case MyReviewsStatus.success:
              return EmptyView(
                title: AppStrings.myReviewsEmptyTitle,
                subtitle: AppStrings.myReviewsEmptyDetail,
                icon: AppIcons.star,
                brandIcon: true,
                actionLabel: AppStrings.browseCourts,
                onAction: () => context.go('/courts'),
              );
          }
        }
        return RefreshIndicator(
          onRefresh: cubit.load,
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 24),
            itemCount: state.reviews.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final r = state.reviews[i];
              return ReviewTile(
                review: r,
                title: r.courtName.isEmpty ? r.courtId : r.courtName,
                trailing: const Icon(
                  AppIcons.chevronRight,
                  size: 16,
                  color: AppColors.tertiaryLabel,
                ),
                // Quay lại thì tải lại: có thể đã sửa/xóa ở trang sân.
                onTap: () async {
                  await context.push('/courts/${r.courtId}');
                  await cubit.load();
                },
              );
            },
          ),
        );
      },
    );
  }
}
