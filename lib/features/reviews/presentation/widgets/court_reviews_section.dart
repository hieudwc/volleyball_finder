import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/theme/app_spacing.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/widgets/app_button.dart';
import 'package:volleyball_finder/core/widgets/inset_group.dart';
import 'package:volleyball_finder/features/auth/domain/auth_repository.dart';
import 'package:volleyball_finder/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:volleyball_finder/features/auth/presentation/cubit/auth_state.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/reviews/domain/review_repository.dart';
import 'package:volleyball_finder/features/reviews/presentation/cubit/court_reviews_cubit.dart';
import 'package:volleyball_finder/features/reviews/presentation/cubit/review_form_cubit.dart';
import 'package:volleyball_finder/features/reviews/presentation/widgets/review_tile.dart';
import 'package:volleyball_finder/features/reviews/presentation/widgets/star_rating.dart';

/// Mục "Đánh giá" ở trang chi tiết sân: điểm tổng, đánh giá của mình, đánh
/// giá của người khác, nút Viết/Sửa đánh giá.
class CourtReviewsSection extends StatelessWidget {
  const CourtReviewsSection({
    super.key,
    required this.court,
    required this.onRatingChanged,
  });

  final Court court;

  /// Điểm của sân đổi sau khi viết/sửa/xóa đánh giá.
  final ValueChanged<CourtRatingUpdate> onRatingChanged;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CourtReviewsCubit(
        reviewRepository: getIt<ReviewRepository>(),
        courtId: court.id,
      )..load(userId: context.read<AuthCubit>().state.user?.uid),
      child: BlocListener<AuthCubit, AuthState>(
        listenWhen: (prev, curr) => prev.user?.uid != curr.user?.uid,
        listener: (context, auth) =>
            context.read<CourtReviewsCubit>().load(userId: auth.user?.uid),
        child: _ReviewsBody(court: court, onRatingChanged: onRatingChanged),
      ),
    );
  }
}

class _ReviewsBody extends StatelessWidget {
  const _ReviewsBody({required this.court, required this.onRatingChanged});

  final Court court;
  final ValueChanged<CourtRatingUpdate> onRatingChanged;

  Future<void> _openForm(BuildContext context) async {
    // Lấy hết trước `await`: màn này có thể đã thay đổi khi quay lại.
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final reviews = context.read<CourtReviewsCubit>();
    final auth = getIt<AuthRepository>();

    if (auth.currentUser == null) {
      await router.push<void>('/sign-in');
      if (auth.currentUser == null) return;
    }
    final result = await router.push<ReviewFormResult>(
      '/courts/${court.id}/review',
      extra: court.name,
    );
    if (result == null) return;
    onRatingChanged(result.update);
    await reviews.load(userId: auth.currentUser?.uid);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            result.deleted ? AppStrings.reviewDeleted : AppStrings.reviewSaved,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourtReviewsCubit, CourtReviewsState>(
      builder: (context, state) {
        final mine = state.myReview;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader(AppStrings.reviewsTitle),
            _SummaryCard(
              court: court,
              hasMine: mine != null,
              onWrite: () => _openForm(context),
            ),
            if (mine != null) ...[
              const SizedBox(height: 16),
              const SectionHeader(AppStrings.yourReview),
              ReviewTile(
                review: mine,
                highlight: true,
                onTap: () => _openForm(context),
                trailing: const Icon(
                  AppIcons.chevronRight,
                  size: 16,
                  color: AppColors.tertiaryLabel,
                ),
              ),
            ],
            const SizedBox(height: 12),
            ..._others(context, state),
          ],
        );
      },
    );
  }

  List<Widget> _others(BuildContext context, CourtReviewsState state) {
    switch (state.status) {
      case CourtReviewsStatus.loading:
        return const [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: CupertinoActivityIndicator(),
          ),
        ];
      case CourtReviewsStatus.failure:
        return [
          _Note(
            text: AppStrings.reviewsLoadError,
            actionLabel: AppStrings.retry,
            onAction: context.read<CourtReviewsCubit>().reload,
          ),
        ];
      case CourtReviewsStatus.success:
        if (state.reviews.isEmpty) {
          return state.myReview == null
              ? const [_Note(text: AppStrings.noReviewsDetail)]
              : const [];
        }
        return [
          for (final r in state.reviews) ...[
            ReviewTile(review: r),
            const SizedBox(height: 10),
          ],
        ];
    }
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.court,
    required this.hasMine,
    required this.onWrite,
  });

  final Court court;
  final bool hasMine;
  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondaryGroupedBackground,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Text(
            court.ratingCount == 0 ? '–' : court.ratingAvg.toStringAsFixed(1),
            style: AppTextStyles.largeTitle,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Màn hẹp: thu nhỏ hàng sao thay vì tràn.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: StarRow(rating: court.ratingAvg, size: 15),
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
          // Nút được tới 2/3 chỗ trống; chỉ co lại (cắt chữ) khi cỡ chữ hệ
          // thống lớn, tránh tràn hàng.
          Flexible(
            flex: 2,
            child: AppButton(
              label: hasMine ? AppStrings.editReview : AppStrings.writeReview,
              icon: hasMine ? AppIcons.edit : AppIcons.star,
              style: AppButtonStyle.tinted,
              size: AppButtonSize.medium,
              onPressed: onWrite,
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text, this.actionLabel, this.onAction});

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.footnote.copyWith(
                color: AppColors.secondaryLabel,
              ),
            ),
          ),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}
