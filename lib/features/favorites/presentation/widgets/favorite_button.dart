import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/widgets/display.dart';
import 'package:volleyball_finder/features/favorites/presentation/cubit/favorites_cubit.dart';

/// Bấm tim cho [courtId]. Chưa đăng nhập thì mở màn đăng nhập; đăng nhập xong
/// sẽ lưu luôn sân này. Trả về kết quả để màn gọi hiện thông báo riêng nếu cần.
Future<FavoriteToggleResult> toggleFavorite(
  BuildContext context,
  String courtId,
) async {
  final cubit = context.read<FavoritesCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);

  // Toàn bộ context/ancestor phải lấy trước `await`: chờ server xong thì
  // widget gọi có thể đã bị gỡ khỏi cây (vd. bỏ sân cuối ở màn Yêu thích).
  if (cubit.state.isSignedIn) unawaited(HapticFeedback.selectionClick());
  var result = await cubit.toggle(courtId);
  if (result == FavoriteToggleResult.needsSignIn) {
    await router.push<void>('/sign-in');
    result = await cubit.toggle(courtId);
    // Vẫn chưa đăng nhập (bấm Bỏ qua): không làm gì thêm.
    if (result == FavoriteToggleResult.needsSignIn) return result;
    if (result == FavoriteToggleResult.added) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(AppStrings.addedToFavorites),
            duration: Duration(seconds: 2),
          ),
        );
    }
  }
  if (result == FavoriteToggleResult.failed) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text(AppStrings.favoriteError)));
  }
  return result;
}

/// Nút tim tròn đặt trên ảnh sân: tim đỏ khi đã lưu.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.courtId, this.onRemoving});

  final String courtId;

  /// Gọi ngay khi bấm bỏ tim (trước khi chờ server), lúc widget còn trên cây:
  /// sau `await` danh sách có thể đã gỡ sân này đi.
  final VoidCallback? onRemoving;

  @override
  Widget build(BuildContext context) {
    final saved = context.select<FavoritesCubit, bool>(
      (c) => c.state.isFavorite(courtId),
    );
    return CircleIconButton(
      icon: saved ? AppIcons.heartFill : AppIcons.heart,
      color: saved ? AppColors.red : AppColors.label,
      tooltip: saved ? AppStrings.removeFavorite : AppStrings.addFavorite,
      onPressed: () {
        if (saved) onRemoving?.call();
        unawaited(toggleFavorite(context, courtId));
      },
    );
  }
}
