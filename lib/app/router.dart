import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/widgets/ios_tab_bar.dart';
import 'package:volleyball_finder/features/courts/presentation/screens/court_detail_screen.dart';
import 'package:volleyball_finder/features/courts/presentation/screens/court_list_screen.dart';
import 'package:volleyball_finder/features/courts/presentation/screens/court_map_screen.dart';
import 'package:volleyball_finder/features/auth/presentation/screens/email_auth_screen.dart';
import 'package:volleyball_finder/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:volleyball_finder/features/favorites/presentation/screens/favorites_screen.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/matches/presentation/screens/court_picker_screen.dart';
import 'package:volleyball_finder/features/matches/presentation/screens/create_match_screen.dart';
import 'package:volleyball_finder/features/matches/presentation/screens/match_detail_screen.dart';
import 'package:volleyball_finder/features/matches/presentation/screens/matches_screen.dart';
import 'package:volleyball_finder/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:volleyball_finder/features/profile/presentation/screens/profile_screen.dart';
import 'package:volleyball_finder/features/reviews/presentation/screens/my_reviews_screen.dart';
import 'package:volleyball_finder/features/reviews/presentation/screens/write_review_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Cấu hình điều hướng `go_router` với bottom navigation 5 tab.
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/courts',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return _MainShellScaffold(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/courts',
              builder: (context, state) => const CourtListScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/map',
              builder: (context, state) => const CourtMapScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/matches',
              builder: (context, state) => const MatchesScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/favorites',
              builder: (context, state) => const FavoritesScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
    // Luồng đăng nhập và sửa hồ sơ mở toàn màn hình, che thanh tab.
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/sign-in',
      pageBuilder: (context, state) =>
          const MaterialPage(fullscreenDialog: true, child: SignInScreen()),
      routes: [
        GoRoute(
          parentNavigatorKey: _rootNavigatorKey,
          path: 'email',
          builder: (context, state) => const EmailAuthScreen(),
        ),
      ],
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/profile/edit',
      pageBuilder: (context, state) => const MaterialPage(
        fullscreenDialog: true,
        child: EditProfileScreen(),
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/profile/reviews',
      builder: (context, state) => const MyReviewsScreen(),
    ),
    // Đăng kèo (`extra`: sân chọn sẵn) và chọn sân (`extra`: id sân đang
    // chọn). Đặt trước `/matches/:matchId` để "new" không bị hiểu là id.
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/matches/new',
      pageBuilder: (context, state) => MaterialPage(
        fullscreenDialog: true,
        child: CreateMatchScreen(court: state.extra as Court?),
      ),
      routes: [
        GoRoute(
          parentNavigatorKey: _rootNavigatorKey,
          path: 'court',
          builder: (context, state) =>
              CourtPickerScreen(selectedId: state.extra as String?),
        ),
      ],
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/matches/:matchId',
      builder: (context, state) =>
          MatchDetailScreen(matchId: state.pathParameters['matchId']!),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/courts/:courtId',
      builder: (context, state) {
        final courtId = state.pathParameters['courtId']!;
        return CourtDetailScreen(courtId: courtId);
      },
      routes: [
        // Viết/sửa đánh giá; `extra` là tên sân.
        GoRoute(
          parentNavigatorKey: _rootNavigatorKey,
          path: 'review',
          pageBuilder: (context, state) => MaterialPage(
            fullscreenDialog: true,
            child: WriteReviewScreen(
              courtId: state.pathParameters['courtId']!,
              courtName: state.extra as String? ?? '',
            ),
          ),
        ),
      ],
    ),
  ],
);

class _MainShellScaffold extends StatelessWidget {
  const _MainShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _tabs = [
    IosTabItem(
      label: AppStrings.tabCourts,
      icon: AppIcons.courts,
      activeIcon: AppIcons.courtsFill,
    ),
    IosTabItem(
      label: AppStrings.tabMap,
      icon: AppIcons.map,
      activeIcon: AppIcons.mapFill,
    ),
    IosTabItem(
      label: AppStrings.tabMatches,
      icon: AppIcons.players,
      activeIcon: AppIcons.playersFill,
    ),
    IosTabItem(
      label: AppStrings.tabFavorites,
      icon: AppIcons.heart,
      activeIcon: AppIcons.heartFill,
    ),
    IosTabItem(
      label: AppStrings.tabProfile,
      icon: AppIcons.person,
      activeIcon: AppIcons.personFill,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Nội dung cuộn xuống dưới thanh tab mờ, như iOS.
      extendBody: true,
      // Không co giãn theo bàn phím ở khung ngoài: mỗi tab tự xử lý.
      // Nếu để mặc định, cả danh sách bị tính lại ở mọi khung hình khi bàn
      // phím trượt lên/xuống, gây giật trên máy yếu.
      resizeToAvoidBottomInset: false,
      body: navigationShell,
      bottomNavigationBar: IosTabBar(
        items: _tabs,
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
