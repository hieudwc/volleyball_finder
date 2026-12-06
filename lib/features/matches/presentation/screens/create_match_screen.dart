import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/theme/app_spacing.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/widgets/form_widgets.dart';
import 'package:volleyball_finder/core/widgets/inset_group.dart';
import 'package:volleyball_finder/core/widgets/pressable.dart';
import 'package:volleyball_finder/features/auth/domain/auth_repository.dart';
import 'package:volleyball_finder/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/matches/domain/match_post.dart';
import 'package:volleyball_finder/features/matches/domain/match_repository.dart';
import 'package:volleyball_finder/features/matches/presentation/cubit/match_form_cubit.dart';
import 'package:volleyball_finder/features/matches/presentation/match_format.dart';
import 'package:volleyball_finder/features/profile/domain/user_profile.dart';

/// Form "Đăng kèo" (toàn màn hình). Trả về id kèo mới khi đăng xong.
class CreateMatchScreen extends StatelessWidget {
  const CreateMatchScreen({super.key, this.court});

  /// Sân chọn sẵn (mở từ trang sân).
  final Court? court;

  @override
  Widget build(BuildContext context) {
    final user = getIt<AuthRepository>().currentUser;
    if (user == null) {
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
      create: (_) => MatchFormCubit(
        matchRepository: getIt<MatchRepository>(),
        hostId: user.uid,
        hostName: name,
        hostAvatar: profile?.photoUrl ?? user.photoUrl,
        phone: profile?.phone,
        skillLevel: profile?.skillLevel,
        court: court,
      ),
      child: const _CreateMatchView(),
    );
  }
}

class _CreateMatchView extends StatefulWidget {
  const _CreateMatchView();

  @override
  State<_CreateMatchView> createState() => _CreateMatchViewState();
}

class _CreateMatchViewState extends State<_CreateMatchView> {
  late final TextEditingController _price;
  late final TextEditingController _phone;
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    final s = context.read<MatchFormCubit>().state;
    _price = TextEditingController(text: s.priceText);
    _phone = TextEditingController(text: s.phone);
  }

  @override
  void dispose() {
    _price.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickCourt(BuildContext context) async {
    final cubit = context.read<MatchFormCubit>();
    final court = await GoRouter.of(
      context,
    ).push<Court>('/matches/new/court', extra: cubit.state.court?.id);
    if (court != null) cubit.courtChanged(court);
  }

  /// Bảng chọn kiểu iOS ở đáy màn hình.
  Future<void> _showPicker(BuildContext context, Widget picker) {
    return showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => Container(
        height: 280,
        color: AppColors.elevatedBackground,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: CupertinoButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text(AppStrings.done),
                ),
              ),
              Expanded(child: picker),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context) {
    final cubit = context.read<MatchFormCubit>();
    final today = DateUtils.dateOnly(cubit.now());
    return _showPicker(
      context,
      CupertinoDatePicker(
        mode: CupertinoDatePickerMode.date,
        initialDateTime: cubit.state.date.isBefore(today)
            ? today
            : cubit.state.date,
        minimumDate: today,
        maximumDate: today.add(const Duration(days: 60)),
        onDateTimeChanged: cubit.dateChanged,
      ),
    );
  }

  Future<void> _pickTime(BuildContext context) {
    final cubit = context.read<MatchFormCubit>();
    final m = cubit.state.startMinutes;
    final d = cubit.state.date;
    return _showPicker(
      context,
      CupertinoDatePicker(
        mode: CupertinoDatePickerMode.time,
        use24hFormat: true,
        minuteInterval: 15,
        initialDateTime: DateTime(
          d.year,
          d.month,
          d.day,
          m ~/ 60,
          (m % 60) ~/ 15 * 15,
        ),
        onDateTimeChanged: (t) => cubit.startChanged(t.hour * 60 + t.minute),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MatchFormCubit>();
    return BlocConsumer<MatchFormCubit, MatchFormState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        if (state.status == MatchFormStatus.success) {
          Navigator.of(context).pop(state.createdId);
        } else if (state.status == MatchFormStatus.failure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(content: Text(AppStrings.matchCreateError)),
            );
        }
      },
      builder: (context, state) {
        final now = cubit.now();
        final submitting = state.status == MatchFormStatus.submitting;
        final canSubmit = state.canSubmit(now);
        return Scaffold(
          backgroundColor: AppColors.groupedBackground,
          appBar: AppBar(
            leadingWidth: 72,
            leading: Center(
              child: Pressable(
                onTap: submitting
                    ? null
                    : () => Navigator.of(context).maybePop(),
                child: Text(
                  AppStrings.cancel,
                  style: AppTextStyles.body.copyWith(color: AppColors.primary),
                ),
              ),
            ),
            title: const Text(AppStrings.createMatch),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: submitting
                      ? const CupertinoActivityIndicator()
                      : Pressable(
                          onTap: canSubmit ? cubit.submit : null,
                          child: Text(
                            AppStrings.post,
                            style: AppTextStyles.headline.copyWith(
                              color: canSubmit
                                  ? AppColors.primary
                                  : AppColors.tertiaryLabel,
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ),
          body: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              16,
              AppSpacing.screen,
              32,
            ),
            children: [
              InsetGroup(
                children: [
                  ListRowTile(
                    title: AppStrings.court,
                    value: state.court?.name ?? AppStrings.chooseCourt,
                    showChevron: true,
                    onTap: submitting ? null : () => _pickCourt(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              InsetGroup(
                header: AppStrings.time,
                children: [
                  ListRowTile(
                    title: AppStrings.date,
                    value: MatchFormat.day(state.date, now),
                    showChevron: true,
                    onTap: submitting ? null : () => _pickDate(context),
                  ),
                  ListRowTile(
                    title: AppStrings.startTime,
                    value: MatchFormat.minutes(state.startMinutes),
                    showChevron: true,
                    onTap: submitting ? null : () => _pickTime(context),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppStrings.duration, style: AppTextStyles.body),
                        const SizedBox(height: 8),
                        AppSegmented(
                          labels: [
                            for (final d in matchDurations)
                              MatchFormat.duration(d),
                          ],
                          selectedIndex: matchDurations.indexOf(
                            state.durationMinutes,
                          ),
                          onChanged: (i) =>
                              cubit.durationChanged(matchDurations[i]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (!state.startsInFuture(now))
                _Hint(text: AppStrings.startInPast, error: true),
              const SizedBox(height: 24),
              InsetGroup(
                header: AppStrings.matchInfo,
                children: [
                  _SlotsRow(
                    value: state.slots,
                    onChanged: submitting ? null : cubit.slotsChanged,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppStrings.skillTitle, style: AppTextStyles.body),
                        const SizedBox(height: 8),
                        AppSegmented(
                          labels: [
                            AppStrings.anySkillShort,
                            for (final s in SkillLevel.values) s.label,
                          ],
                          selectedIndex: state.skillLevel == null
                              ? 0
                              : state.skillLevel!.index + 1,
                          onChanged: (i) => cubit.skillChanged(
                            i == 0 ? null : SkillLevel.values[i - 1],
                          ),
                        ),
                      ],
                    ),
                  ),
                  FormFieldRow(
                    label: AppStrings.pricePerPersonLabel,
                    controller: _price,
                    hintText: AppStrings.freeOrSplit,
                    keyboardType: TextInputType.number,
                    enabled: !submitting,
                    onChanged: cubit.priceChanged,
                    trailing: Text(
                      'đ',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.secondaryLabel,
                      ),
                    ),
                  ),
                  FormFieldRow(
                    label: AppStrings.contactPhone,
                    controller: _phone,
                    hintText: AppStrings.contactPhoneHint,
                    keyboardType: TextInputType.phone,
                    enabled: !submitting,
                    onChanged: cubit.phoneChanged,
                  ),
                ],
              ),
              if (state.priceInvalid)
                _Hint(text: AppStrings.priceInvalid, error: true)
              else if (state.price > 0)
                _Hint(text: MatchFormat.price(state.price)),
              const SizedBox(height: 24),
              const SectionHeader(AppStrings.matchNote),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
                decoration: BoxDecoration(
                  color: AppColors.secondaryGroupedBackground,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: TextField(
                  controller: _note,
                  enabled: !submitting,
                  onChanged: cubit.noteChanged,
                  minLines: 3,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                  style: AppTextStyles.body,
                  decoration: const InputDecoration(
                    hintText: AppStrings.matchNoteHint,
                    border: InputBorder.none,
                    isCollapsed: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
              _Hint(
                text: state.noteTooLong
                    ? AppStrings.noteTooLong
                    : AppStrings.matchPublicNote,
                error: state.noteTooLong,
                trailing: '${state.note.trim().length}/${MatchPost.maxNote}',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.text, this.error = false, this.trailing});

  final String text;
  final bool error;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.footnote.copyWith(
      color: error ? AppColors.red : AppColors.secondaryLabel,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Row(
        children: [
          Expanded(child: Text(text, style: style)),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            Text(trailing!, style: style),
          ],
        ],
      ),
    );
  }
}

/// "Cần thêm  [−] 2 người [+]".
class _SlotsRow extends StatelessWidget {
  const _SlotsRow({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    Widget button(IconData icon, int next, bool enabled, String label) {
      final on = enabled && onChanged != null;
      return Semantics(
        button: true,
        label: label,
        child: Pressable(
          onTap: on
              ? () {
                  HapticFeedback.selectionClick();
                  onChanged!(next);
                }
              : null,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.tertiaryFill,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 16,
              color: on ? AppColors.primary : AppColors.tertiaryLabel,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(AppStrings.slotsNeeded, style: AppTextStyles.body),
          ),
          button(CupertinoIcons.minus, value - 1, value > 1, 'Bớt 1 người'),
          SizedBox(
            width: 72,
            child: Text(
              '$value ${AppStrings.slotsLeftSuffix}',
              textAlign: TextAlign.center,
              style: AppTextStyles.headline,
            ),
          ),
          button(
            AppIcons.plus,
            value + 1,
            value < MatchPost.maxSlots,
            'Thêm 1 người',
          ),
        ],
      ),
    );
  }
}
