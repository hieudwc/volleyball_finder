import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/theme/app_spacing.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/utils/name_initials.dart';
import 'package:volleyball_finder/core/widgets/app_button.dart';
import 'package:volleyball_finder/core/widgets/empty_view.dart';
import 'package:volleyball_finder/core/widgets/error_view.dart';
import 'package:volleyball_finder/core/widgets/inset_group.dart';
import 'package:volleyball_finder/core/widgets/pressable.dart';
import 'package:volleyball_finder/features/auth/domain/auth_repository.dart';
import 'package:volleyball_finder/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:volleyball_finder/features/matches/domain/match_post.dart';
import 'package:volleyball_finder/features/matches/domain/match_repository.dart';
import 'package:volleyball_finder/features/matches/presentation/cubit/match_detail_cubit.dart';
import 'package:volleyball_finder/features/matches/presentation/match_format.dart';
import 'package:volleyball_finder/features/matches/presentation/widgets/match_card.dart';
import 'package:volleyball_finder/features/profile/presentation/widgets/profile_avatar.dart';

/// Chi tiết kèo: thông tin, người tham gia (realtime), nút Tham gia / Rời
/// kèo / Hủy kèo, chủ kèo đánh dấu ai đã đóng tiền.
class MatchDetailScreen extends StatelessWidget {
  const MatchDetailScreen({super.key, required this.matchId});

  final String matchId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MatchDetailCubit(
        matchRepository: getIt<MatchRepository>(),
        matchId: matchId,
      )..start(),
      child: Scaffold(
        backgroundColor: AppColors.groupedBackground,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(AppIcons.back, color: AppColors.primary),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: const Text(AppStrings.matchTitle),
        ),
        // Nút ở bottomNavigationBar để thông báo (SnackBar) nổi phía trên,
        // không che nút.
        bottomNavigationBar: BlocBuilder<MatchDetailCubit, MatchDetailState>(
          builder: (context, state) {
            final match = state.match;
            if (state.status != MatchDetailStatus.success || match == null) {
              return const SizedBox.shrink();
            }
            return _ActionBar(
              match: match,
              userId: context.select<AuthCubit, String?>(
                (c) => c.state.user?.uid,
              ),
              busy: state.busy,
              now: DateTime.now(),
            );
          },
        ),
        body: BlocBuilder<MatchDetailCubit, MatchDetailState>(
          builder: (context, state) {
            switch (state.status) {
              case MatchDetailStatus.loading:
                return const Center(
                  child: CupertinoActivityIndicator(radius: 14),
                );
              case MatchDetailStatus.failure:
                return ErrorView(
                  message: AppStrings.matchLoadError,
                  onRetry: context.read<MatchDetailCubit>().retry,
                );
              case MatchDetailStatus.notFound:
                return const EmptyView(
                  title: AppStrings.matchNotFound,
                  icon: AppIcons.players,
                );
              case MatchDetailStatus.success:
                return _MatchDetailBody(state: state);
            }
          },
        ),
      ),
    );
  }
}

class _MatchDetailBody extends StatelessWidget {
  const _MatchDetailBody({required this.state});

  final MatchDetailState state;

  @override
  Widget build(BuildContext context) {
    final match = state.match!;
    final uid = context.select<AuthCubit, String?>((c) => c.state.user?.uid);
    final now = DateTime.now();
    final isHost = match.isHost(uid);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        8,
        AppSpacing.screen,
        24,
      ),
      children: [
        _Summary(match: match, now: now),
        const SizedBox(height: 20),
        InsetGroup(
          dividerInset: 57,
          children: [
            ListRowTile(
              icon: AppIcons.courts,
              title: AppStrings.court,
              value: match.courtName,
              showChevron: true,
              onTap: () => context.push('/courts/${match.courtId}'),
            ),
            ListRowTile(
              icon: AppIcons.clock,
              title: AppStrings.time,
              value: MatchFormat.when(match, now),
            ),
            ListRowTile(
              icon: AppIcons.players,
              title: AppStrings.slotsNeeded,
              value:
                  '${match.slotsFilled}/${match.slotsNeeded} '
                  '${AppStrings.slotsLeftSuffix}',
            ),
            ListRowTile(
              icon: AppIcons.star,
              title: AppStrings.skillTitle,
              value: match.skillLevel?.label ?? AppStrings.anySkill,
            ),
            ListRowTile(
              icon: AppIcons.price,
              title: AppStrings.pricePerPersonLabel,
              value: MatchFormat.price(match.pricePerPerson),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _HostRow(match: match, isHost: isHost),
        if (match.note.trim().isNotEmpty) ...[
          const SizedBox(height: 20),
          const SectionHeader(AppStrings.matchNote),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.secondaryGroupedBackground,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Text(match.note, style: AppTextStyles.body),
          ),
        ],
        const SizedBox(height: 20),
        _Participants(
          match: match,
          participants: state.participants,
          userId: uid,
          isHost: isHost,
        ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.match, required this.now});

  final MatchPost match;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MatchStatusPill(match: match, now: now),
        const SizedBox(height: 10),
        Text(
          '${MatchFormat.day(match.startAt, now)}, '
          '${MatchFormat.timeRange(match.startAt, match.endAt)}',
          style: AppTextStyles.title2,
        ),
        const SizedBox(height: 4),
        Text(
          [
            match.courtName,
            match.district,
          ].where((s) => s.isNotEmpty).join(' · '),
          style: AppTextStyles.subheadline.copyWith(
            color: AppColors.secondaryLabel,
          ),
        ),
      ],
    );
  }
}

class _HostRow extends StatelessWidget {
  const _HostRow({required this.match, required this.isHost});

  final MatchPost match;
  final bool isHost;

  Future<void> _call(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await launchUrl(
      Uri(scheme: 'tel', path: match.contactPhone!.trim()),
    );
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.cannotOpenPhone)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final phone = match.contactPhone?.trim() ?? '';
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.secondaryGroupedBackground,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          ProfileAvatar(
            initials: nameInitials(match.hostName),
            photoUrl: match.hostAvatar,
            size: 40,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isHost
                      ? '${match.hostName} (${AppStrings.you})'
                      : match.hostName,
                  style: AppTextStyles.headline,
                ),
                Text(
                  phone.isEmpty
                      ? AppStrings.hostedBy
                      : '${AppStrings.hostedBy} · $phone',
                  style: AppTextStyles.footnote.copyWith(
                    color: AppColors.secondaryLabel,
                  ),
                ),
              ],
            ),
          ),
          if (phone.isNotEmpty && !isHost)
            AppButton(
              label: AppStrings.call,
              icon: AppIcons.phone,
              style: AppButtonStyle.tinted,
              size: AppButtonSize.medium,
              onPressed: () => _call(context),
            ),
        ],
      ),
    );
  }
}

class _Participants extends StatelessWidget {
  const _Participants({
    required this.match,
    required this.participants,
    required this.userId,
    required this.isHost,
  });

  final MatchPost match;
  final List<MatchParticipant> participants;
  final String? userId;
  final bool isHost;

  Future<void> _togglePaid(BuildContext context, MatchParticipant p) async {
    final messenger = ScaffoldMessenger.of(context);
    HapticFeedback.selectionClick();
    final result = await context.read<MatchDetailCubit>().togglePaid(p);
    if (!result.ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.matchActionError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final header =
        '${AppStrings.participants} (${participants.length}/'
        '${match.slotsNeeded})';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(header),
        if (participants.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              AppStrings.noParticipants,
              style: AppTextStyles.footnote.copyWith(
                color: AppColors.secondaryLabel,
              ),
            ),
          )
        else ...[
          InsetGroup(
            dividerInset: 64,
            children: [
              for (final p in participants)
                _ParticipantRow(
                  participant: p,
                  isMe: p.userId == userId,
                  onTap: isHost && !match.isCancelled
                      ? () => _togglePaid(context, p)
                      : null,
                ),
            ],
          ),
          if (isHost && !match.isCancelled)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Text(
                AppStrings.paidHint,
                style: AppTextStyles.footnote.copyWith(
                  color: AppColors.secondaryLabel,
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _ParticipantRow extends StatelessWidget {
  const _ParticipantRow({
    required this.participant,
    required this.isMe,
    this.onTap,
  });

  final MatchParticipant participant;
  final bool isMe;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final paid = participant.paid;
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          ProfileAvatar(
            initials: nameInitials(participant.name),
            photoUrl: participant.avatarUrl,
            size: 36,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isMe
                  ? '${participant.name} (${AppStrings.you})'
                  : participant.name,
              style: AppTextStyles.body,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(
            paid ? CupertinoIcons.checkmark_circle_fill : CupertinoIcons.circle,
            size: 18,
            color: paid ? AppColors.green : AppColors.tertiaryLabel,
          ),
          const SizedBox(width: 4),
          Text(
            paid ? AppStrings.paid : AppStrings.unpaid,
            style: AppTextStyles.footnote.copyWith(
              color: paid ? AppColors.green : AppColors.secondaryLabel,
            ),
          ),
        ],
      ),
    );
    return Semantics(
      button: onTap != null,
      child: onTap == null ? row : Pressable(onTap: onTap, child: row),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.match,
    required this.userId,
    required this.busy,
    required this.now,
  });

  final MatchPost match;
  final String? userId;
  final bool busy;
  final DateTime now;

  static String _errorText(MatchError? e) => switch (e) {
    MatchError.full => AppStrings.matchErrorFull,
    MatchError.started => AppStrings.matchErrorStarted,
    MatchError.cancelled => AppStrings.matchErrorCancelled,
    MatchError.notFound => AppStrings.matchNotFound,
    _ => AppStrings.matchActionError,
  };

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    String? detail,
    required String action,
  }) async {
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(title),
        content: detail == null ? null : Text(detail),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(AppStrings.keep),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _join(BuildContext context) async {
    // Lấy hết trước `await`.
    final cubit = context.read<MatchDetailCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final authCubit = context.read<AuthCubit>();
    final auth = getIt<AuthRepository>();

    if (auth.currentUser == null) {
      await router.push<void>('/sign-in');
    }
    final user = auth.currentUser;
    if (user == null) return;
    // Đăng nhập xong mới biết là chủ kèo/đã tham gia hay chưa.
    final m = cubit.state.match;
    if (m == null || m.isHost(user.uid) || m.isMember(user.uid)) return;

    final profile = authCubit.state.profile;
    final name = profile?.displayName.trim().isNotEmpty ?? false
        ? profile!.displayName
        : (user.displayName ?? user.email?.split('@').first ?? '');
    HapticFeedback.mediumImpact();
    final result = await cubit.join(
      userId: user.uid,
      name: name,
      avatarUrl: profile?.photoUrl ?? user.photoUrl,
    );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            result.ok ? AppStrings.joinedMatch : _errorText(result.error),
          ),
        ),
      );
  }

  Future<void> _leave(BuildContext context) async {
    final cubit = context.read<MatchDetailCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final uid = userId!;
    if (!await _confirm(
      context,
      title: AppStrings.leaveMatchConfirm,
      action: AppStrings.leaveMatch,
    )) {
      return;
    }
    final result = await cubit.leave(uid);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            result.ok ? AppStrings.leftMatch : _errorText(result.error),
          ),
        ),
      );
  }

  Future<void> _cancel(BuildContext context) async {
    final cubit = context.read<MatchDetailCubit>();
    final messenger = ScaffoldMessenger.of(context);
    if (!await _confirm(
      context,
      title: AppStrings.cancelMatchConfirm,
      detail: AppStrings.cancelMatchDetail,
      action: AppStrings.cancelMatch,
    )) {
      return;
    }
    final result = await cubit.cancel();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            result.ok ? AppStrings.cancelledMatch : _errorText(result.error),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final started = match.hasStarted(now);
    final (
      String label,
      AppButtonStyle style,
      VoidCallback? onPressed,
    ) = switch (match) {
      _ when match.isCancelled => (
        AppStrings.matchCancelled,
        AppButtonStyle.gray,
        null,
      ),
      _ when match.hasEnded(now) => (
        AppStrings.matchEnded,
        AppButtonStyle.gray,
        null,
      ),
      _ when match.isHost(userId) && !started => (
        AppStrings.cancelMatch,
        AppButtonStyle.gray,
        () => _cancel(context),
      ),
      _ when match.isMember(userId) && !started => (
        AppStrings.leaveMatch,
        AppButtonStyle.gray,
        () => _leave(context),
      ),
      _ when started => (AppStrings.matchStarted, AppButtonStyle.gray, null),
      _ when match.isFull && !match.isMember(userId) => (
        AppStrings.matchFull,
        AppButtonStyle.gray,
        null,
      ),
      _ when match.isHost(userId) || match.isMember(userId) => (
        AppStrings.joined,
        AppButtonStyle.gray,
        null,
      ),
      _ => (AppStrings.joinMatch, AppButtonStyle.filled, () => _join(context)),
    };
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.barMaterial,
        border: Border(top: BorderSide(color: AppColors.separator, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: busy
              ? const SizedBox(
                  height: 50,
                  child: Center(child: CupertinoActivityIndicator()),
                )
              : AppButton(
                  label: label,
                  style: style,
                  expand: true,
                  onPressed: onPressed,
                ),
        ),
      ),
    );
  }
}
