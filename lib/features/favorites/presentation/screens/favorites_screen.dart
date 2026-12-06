import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/widgets/display.dart';
import 'package:volleyball_finder/core/widgets/empty_view.dart';
import 'package:volleyball_finder/core/widgets/error_view.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';
import 'package:volleyball_finder/features/courts/presentation/widgets/court_card.dart';
import 'package:volleyball_finder/features/favorites/presentation/cubit/favorite_courts_cubit.dart';
import 'package:volleyball_finder/features/favorites/presentation/cubit/favorites_cubit.dart';

/// Tab "Yêu thích": các sân đã lưu, mới lưu đứng trước.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          FavoriteCourtsCubit(courtRepository: getIt<CourtRepository>())
            ..sync(context.read<FavoritesCubit>().state.ids),
      child: BlocListener<FavoritesCubit, FavoritesState>(
        listenWhen: (prev, curr) => prev.ids != curr.ids,
        listener: (context, state) =>
            context.read<FavoriteCourtsCubit>().sync(state.ids),
        child: Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const LargeTitleHeader(title: AppStrings.tabFavorites),
                Expanded(
                  child: BlocBuilder<FavoritesCubit, FavoritesState>(
                    buildWhen: (prev, curr) =>
                        prev.status != curr.status ||
                        prev.ids.isEmpty != curr.ids.isEmpty,
                    builder: (context, fav) {
                      if (!fav.isSignedIn) {
                        return EmptyView(
                          title: AppStrings.favoritesSignInTitle,
                          subtitle: AppStrings.favoritesSignInDetail,
                          icon: AppIcons.heart,
                          brandIcon: true,
                          actionLabel: AppStrings.signIn,
                          onAction: () => context.push('/sign-in'),
                        );
                      }
                      if (fav.status == FavoritesStatus.loading) {
                        return const Center(
                          child: CupertinoActivityIndicator(radius: 14),
                        );
                      }
                      if (fav.status == FavoritesStatus.failure &&
                          fav.ids.isEmpty) {
                        return const ErrorView(
                          message: AppStrings.favoritesLoadError,
                        );
                      }
                      if (fav.ids.isEmpty) {
                        return EmptyView(
                          title: AppStrings.favoritesEmptyTitle,
                          subtitle: AppStrings.favoritesEmptyDetail,
                          icon: AppIcons.heart,
                          brandIcon: true,
                          actionLabel: AppStrings.browseCourts,
                          onAction: () => context.go('/courts'),
                        );
                      }
                      return const _FavoriteCourtList();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FavoriteCourtList extends StatelessWidget {
  const _FavoriteCourtList();

  /// Gọi ngay lúc bấm bỏ tim (chưa chờ server), khi danh sách còn trên cây.
  /// Lấy sẵn cubit: bỏ sân cuối cùng thì danh sách bị gỡ, context không còn
  /// dùng được lúc bấm Hoàn tác.
  void _onRemoving(BuildContext context, String courtId) {
    final favorites = context.read<FavoritesCubit>();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text(AppStrings.removedFromFavorites),
          action: SnackBarAction(
            label: AppStrings.undo,
            onPressed: () => favorites.toggle(courtId),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return BlocBuilder<FavoriteCourtsCubit, FavoriteCourtsState>(
      builder: (context, state) {
        final courts = state.courts;
        if (courts.isEmpty) {
          if (state.status == FavoriteCourtsStatus.failure) {
            return ErrorView(
              message: AppStrings.favoritesLoadError,
              onRetry: context.read<FavoriteCourtsCubit>().retry,
            );
          }
          return const Center(child: CupertinoActivityIndicator(radius: 14));
        }
        return ListView(
          padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 16),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
              child: Text(
                '${courts.length} ${AppStrings.savedCourtsSummary}',
                style: AppTextStyles.footnote.copyWith(
                  color: AppColors.secondaryLabel,
                ),
              ),
            ),
            for (final court in courts) ...[
              CourtCard(
                key: ValueKey(court.id),
                court: court,
                onTap: () => context.push('/courts/${court.id}'),
                onFavoriteRemoving: () => _onRemoving(context, court.id),
              ),
              const SizedBox(height: 16),
            ],
          ],
        );
      },
    );
  }
}
