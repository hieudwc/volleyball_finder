import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/features/auth/data/fake_auth_repository.dart';
import 'package:volleyball_finder/features/favorites/data/fake_favorites_repository.dart';
import 'package:volleyball_finder/features/favorites/presentation/cubit/favorites_cubit.dart';

/// Bọc [child] bằng [FavoritesCubit] dùng dữ liệu giả (chưa đăng nhập), cho
/// test từng màn hình có nút tim.
Widget withFavorites(Widget child) {
  return BlocProvider(
    create: (_) => FavoritesCubit(
      authRepository: FakeAuthRepository(delay: Duration.zero),
      favoritesRepository: FakeFavoritesRepository(),
    )..start(),
    child: child,
  );
}
