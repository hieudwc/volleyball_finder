import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/widgets/app_button.dart';
import 'package:volleyball_finder/core/widgets/display.dart';
import 'package:volleyball_finder/core/widgets/empty_view.dart';
import 'package:volleyball_finder/core/widgets/error_view.dart';
import 'package:volleyball_finder/core/widgets/form_widgets.dart';
import 'package:volleyball_finder/features/auth/domain/auth_repository.dart';
import 'package:volleyball_finder/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:volleyball_finder/features/auth/presentation/cubit/auth_state.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/matches/domain/match_repository.dart';
import 'package:volleyball_finder/features/matches/presentation/cubit/match_list_cubit.dart';
import 'package:volleyball_finder/features/matches/presentation/widgets/match_card.dart';

/// Mở form đăng kèo; chưa đăng nhập thì đăng nhập trước.
/// Đăng xong thì mở luôn trang chi tiết kèo mới. [court]: sân chọn sẵn.
Future<void> openCreateMatch(BuildContext context, {Court? court}) async {
  final router = GoRouter.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final auth = getIt<AuthRepository>();
  if (auth.currentUser == null) {
    await router.push<void>('/sign-in');
    if (auth.currentUser == null) return;
  }
  final id = await router.push<String>('/matches/new', extra: court);
  if (id == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(content: Text(AppStrings.matchCreated)));
  await router.push<void>('/matches/$id');
}

/// Tab "Tìm kèo": kèo sắp tới / kèo của tôi, nút nổi "Đăng kèo".
class MatchesScreen extends StatelessWidget {
  const MatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MatchListCubit(
        matchRepository: getIt<MatchRepository>(),
        userId: context.read<AuthCubit>().state.user?.uid,
      )..start(),
      child: BlocListener<AuthCubit, AuthState>(
        listenWhen: (prev, curr) => prev.user?.uid != curr.user?.uid,
        listener: (context, auth) =>
            context.read<MatchListCubit>().userChanged(auth.user?.uid),
        child: const _MatchesView(),
      ),
    );
  }
}

class _MatchesView extends StatelessWidget {
  const _MatchesView();

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const LargeTitleHeader(title: AppStrings.tabMatches),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: BlocBuilder<MatchListCubit, MatchListState>(
                    buildWhen: (p, c) => p.tab != c.tab,
                    builder: (context, state) => AppSegmented(
                      labels: const [
                        AppStrings.matchesUpcoming,
                        AppStrings.matchesMine,
                      ],
                      selectedIndex: state.tab.index,
                      onChanged: (i) => context
                          .read<MatchListCubit>()
                          .selectTab(MatchTab.values[i]),
                    ),
                  ),
                ),
                const Expanded(child: _MatchList()),
              ],
            ),
          ),
          // Nút nổi "Đăng kèo" ngay trên thanh tab.
          Positioned(
            right: 16,
            bottom: bottomInset + 16,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: AppButton(
                label: AppStrings.createMatch,
                icon: AppIcons.plus,
                onPressed: () => openCreateMatch(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchList extends StatelessWidget {
  const _MatchList();

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return BlocBuilder<MatchListCubit, MatchListState>(
      builder: (context, state) {
        final cubit = context.read<MatchListCubit>();
        if (state.needsSignIn) {
          return EmptyView(
            title: AppStrings.matchesSignInTitle,
            subtitle: AppStrings.matchesSignInDetail,
            icon: AppIcons.players,
            brandIcon: true,
            actionLabel: AppStrings.signIn,
            onAction: () => context.push('/sign-in'),
          );
        }
        if (state.matches.isEmpty) {
          switch (state.status) {
            case MatchListStatus.loading:
              return const Center(
                child: CupertinoActivityIndicator(radius: 14),
              );
            case MatchListStatus.failure:
              return ErrorView(
                message: AppStrings.matchesLoadError,
                onRetry: cubit.retry,
              );
            case MatchListStatus.success:
              final mine = state.tab == MatchTab.mine;
              return EmptyView(
                title: mine
                    ? AppStrings.myMatchesEmptyTitle
                    : AppStrings.matchesEmptyTitle,
                subtitle: mine
                    ? AppStrings.myMatchesEmptyDetail
                    : AppStrings.matchesEmptyDetail,
                icon: AppIcons.players,
                brandIcon: true,
              );
          }
        }
        final now = DateTime.now();
        return ListView.separated(
          // Chừa chỗ cho nút nổi "Đăng kèo".
          padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 88),
          itemCount: state.matches.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final m = state.matches[i];
            return MatchCard(
              key: ValueKey(m.id),
              match: m,
              now: now,
              userId: state.userId,
              onTap: () => context.push('/matches/${m.id}'),
            );
          },
        );
      },
    );
  }
}
