import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/widgets/ios_tab_bar.dart';
import 'package:volleyball_finder/core/widgets/placeholder_screen.dart';
import 'package:volleyball_finder/features/courts/presentation/screens/court_detail_screen.dart';
import 'package:volleyball_finder/features/courts/presentation/screens/court_list_screen.dart';
import 'package:volleyball_finder/features/courts/presentation/screens/court_map_screen.dart';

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
              builder: (context, state) => const PlaceholderScreen(
                title: AppStrings.tabMatches,
                icon: AppIcons.players,
                message: AppStrings.matchesComingSoonTitle,
                detail: AppStrings.matchesComingSoonDetail,
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/favorites',
              builder: (context, state) => const PlaceholderScreen(
                title: AppStrings.tabFavorites,
                icon: AppIcons.heart,
                message: AppStrings.favoritesComingSoonTitle,
                detail: AppStrings.favoritesComingSoonDetail,
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const PlaceholderScreen(
                title: AppStrings.tabProfile,
                icon: AppIcons.person,
                message: AppStrings.profileComingSoonTitle,
                detail: AppStrings.profileComingSoonDetail,
              ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/courts/:courtId',
      builder: (context, state) {
        final courtId = state.pathParameters['courtId']!;
        return CourtDetailScreen(courtId: courtId);
      },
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
