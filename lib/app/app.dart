import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/features/auth/domain/auth_repository.dart';
import 'package:volleyball_finder/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:volleyball_finder/features/favorites/domain/favorites_repository.dart';
import 'package:volleyball_finder/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:volleyball_finder/features/profile/domain/profile_repository.dart';
import 'package:volleyball_finder/app/router.dart';
import 'package:volleyball_finder/app/theme.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';

class VolleyballFinderApp extends StatelessWidget {
  const VolleyballFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    // AuthCubit và FavoritesCubit đặt ở gốc: mọi màn hình cùng biết trạng
    // thái đăng nhập và nút tim ở đâu cũng đồng bộ.
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthCubit(
            authRepository: getIt<AuthRepository>(),
            profileRepository: getIt<ProfileRepository>(),
          )..start(),
        ),
        BlocProvider(
          create: (_) => FavoritesCubit(
            authRepository: getIt<AuthRepository>(),
            favoritesRepository: getIt<FavoritesRepository>(),
          )..start(),
        ),
      ],
      child: MaterialApp.router(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: appRouter,
      ),
    );
  }
}
