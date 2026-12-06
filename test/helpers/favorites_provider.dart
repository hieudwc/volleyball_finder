import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/features/auth/data/fake_auth_repository.dart';
import 'package:volleyball_finder/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:volleyball_finder/features/favorites/data/fake_favorites_repository.dart';
import 'package:volleyball_finder/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:volleyball_finder/features/profile/data/fake_profile_repository.dart';

/// Bọc [child] bằng các cubit đặt ở gốc app ([AuthCubit], [FavoritesCubit])
/// dùng dữ liệu giả (chưa đăng nhập), cho test từng màn hình riêng lẻ.
Widget withFavorites(Widget child) {
  final auth = FakeAuthRepository(delay: Duration.zero);
  return MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => AuthCubit(
          authRepository: auth,
          profileRepository: FakeProfileRepository(),
        )..start(),
      ),
      BlocProvider(
        create: (_) => FavoritesCubit(
          authRepository: auth,
          favoritesRepository: FakeFavoritesRepository(),
        )..start(),
      ),
    ],
    child: child,
  );
}
