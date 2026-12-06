import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/theme/app_spacing.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/widgets/inset_group.dart';
import 'package:volleyball_finder/core/widgets/pressable.dart';
import 'package:volleyball_finder/features/auth/domain/auth_repository.dart';
import 'package:volleyball_finder/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:volleyball_finder/features/reviews/domain/review.dart';
import 'package:volleyball_finder/features/reviews/domain/review_repository.dart';
import 'package:volleyball_finder/features/reviews/presentation/cubit/review_form_cubit.dart';
import 'package:volleyball_finder/features/reviews/presentation/widgets/star_rating.dart';

/// Viết/sửa đánh giá một sân (mở toàn màn hình). Trả về [ReviewFormResult]
/// khi lưu hoặc xóa xong.
class WriteReviewScreen extends StatelessWidget {
  const WriteReviewScreen({
    super.key,
    required this.courtId,
    required this.courtName,
  });

  final String courtId;
  final String courtName;

  @override
  Widget build(BuildContext context) {
    final user = getIt<AuthRepository>().currentUser;
    if (user == null) {
      // Bị đăng xuất giữa chừng: quay lại.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => Navigator.of(context).maybePop(),
      );
      return const Scaffold(body: Center(child: CupertinoActivityIndicator()));
    }
    final profile = context.read<AuthCubit>().state.profile;
    final name = profile?.displayName.trim().isNotEmpty ?? false
        ? profile!.displayName
        : (user.displayName ?? user.email?.split('@').first ?? '');
    return BlocProvider(
      create: (_) => ReviewFormCubit(
        reviewRepository: getIt<ReviewRepository>(),
        courtId: courtId,
        courtName: courtName,
        userId: user.uid,
        userName: name,
        userAvatar: profile?.photoUrl ?? user.photoUrl,
      )..load(),
      child: _WriteReviewView(courtName: courtName),
    );
  }
}

class _WriteReviewView extends StatefulWidget {
  const _WriteReviewView({required this.courtName});

  final String courtName;

  @override
  State<_WriteReviewView> createState() => _WriteReviewViewState();
}

class _WriteReviewViewState extends State<_WriteReviewView> {
  final _comment = TextEditingController();
  bool _filled = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final cubit = context.read<ReviewFormCubit>();
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text(AppStrings.deleteReviewConfirm),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
    if (ok ?? false) await cubit.delete();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ReviewFormCubit>();
    return BlocConsumer<ReviewFormCubit, ReviewFormState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        switch (state.status) {
          case ReviewFormStatus.editing:
            // Lần đầu có dữ liệu (đánh giá cũ): điền vào ô nhận xét.
            if (!_filled) {
              _filled = true;
              _comment.text = state.comment;
            }
          case ReviewFormStatus.saved:
          case ReviewFormStatus.deleted:
            Navigator.of(context).pop(
              ReviewFormResult(
                update: state.result!,
                deleted: state.status == ReviewFormStatus.deleted,
              ),
            );
          case ReviewFormStatus.failure:
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(content: Text(AppStrings.reviewSaveError)),
              );
          case ReviewFormStatus.loading:
          case ReviewFormStatus.saving:
            break;
        }
      },
      builder: (context, state) {
        final saving = state.status == ReviewFormStatus.saving;
        return Scaffold(
          backgroundColor: AppColors.groupedBackground,
          appBar: AppBar(
            leadingWidth: 72,
            leading: Center(
              child: Pressable(
                onTap: saving ? null : () => Navigator.of(context).maybePop(),
                child: Text(
                  AppStrings.cancel,
                  style: AppTextStyles.body.copyWith(color: AppColors.primary),
                ),
              ),
            ),
            title: Text(
              state.isEditing
                  ? AppStrings.editReview
                  : AppStrings.reviewFormTitle,
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: saving
                      ? const CupertinoActivityIndicator()
                      : Pressable(
                          onTap: state.canSubmit ? cubit.save : null,
                          child: Text(
                            state.isEditing ? AppStrings.save : AppStrings.send,
                            style: AppTextStyles.headline.copyWith(
                              color: state.canSubmit
                                  ? AppColors.primary
                                  : AppColors.tertiaryLabel,
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ),
          body: state.status == ReviewFormStatus.loading
              ? const Center(child: CupertinoActivityIndicator(radius: 14))
              : ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    20,
                    AppSpacing.screen,
                    32,
                  ),
                  children: [
                    Text(
                      widget.courtName,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.title3,
                    ),
                    const SizedBox(height: 16),
                    StarRatingInput(
                      value: state.rating,
                      onChanged: saving ? null : cubit.ratingChanged,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.rating == 0
                          ? AppStrings.tapToRate
                          : AppStrings.ratingLabels[state.rating - 1],
                      textAlign: TextAlign.center,
                      style: AppTextStyles.subheadline.copyWith(
                        color: state.rating == 0
                            ? AppColors.secondaryLabel
                            : AppColors.label,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const SectionHeader(AppStrings.commentLabel),
                    Container(
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryGroupedBackground,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: TextField(
                        controller: _comment,
                        enabled: !saving,
                        onChanged: cubit.commentChanged,
                        minLines: 5,
                        maxLines: 10,
                        textCapitalization: TextCapitalization.sentences,
                        style: AppTextStyles.body,
                        decoration: const InputDecoration(
                          hintText: AppStrings.commentHint,
                          border: InputBorder.none,
                          isCollapsed: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              state.commentTooLong
                                  ? AppStrings.commentTooLong
                                  : AppStrings.reviewPublicNote,
                              style: AppTextStyles.footnote.copyWith(
                                color: state.commentTooLong
                                    ? AppColors.red
                                    : AppColors.secondaryLabel,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${state.comment.trim().length}/${Review.maxComment}',
                            style: AppTextStyles.footnote.copyWith(
                              color: state.commentTooLong
                                  ? AppColors.red
                                  : AppColors.secondaryLabel,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (state.isEditing) ...[
                      const SizedBox(height: 32),
                      InsetGroup(
                        children: [
                          ListRowTile(
                            icon: AppIcons.trash,
                            title: AppStrings.deleteReview,
                            titleColor: AppColors.red,
                            onTap: saving
                                ? null
                                : () => _confirmDelete(context),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
        );
      },
    );
  }
}
