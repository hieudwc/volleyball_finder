import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/widgets/app_button.dart';
import 'package:volleyball_finder/core/widgets/pressable.dart';
import 'package:volleyball_finder/features/auth/domain/auth_repository.dart';
import 'package:volleyball_finder/features/auth/presentation/auth_error_message.dart';
import 'package:volleyball_finder/features/auth/presentation/cubit/sign_in_cubit.dart';

/// Màn chào mừng/đăng nhập (Figma › 06 › 6.1): Google hoặc Email.
class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignInCubit(authRepository: getIt<AuthRepository>()),
      child: BlocConsumer<SignInCubit, SignInState>(
        listener: (context, state) {
          if (state.status == SignInStatus.success) {
            Navigator.of(context).maybePop();
          }
          if (state.status == SignInStatus.failure && state.error != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.error!.message)));
          }
        },
        builder: (context, state) {
          final cubit = context.read<SignInCubit>();
          return Scaffold(
            backgroundColor: AppColors.secondaryGroupedBackground,
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Pressable(
                                onTap: state.isSubmitting
                                    ? null
                                    : () => Navigator.of(context).maybePop(),
                                semanticLabel: AppStrings.cancel,
                                child: const Padding(
                                  padding: EdgeInsets.all(6),
                                  child: Icon(
                                    AppIcons.close,
                                    color: AppColors.secondaryLabel,
                                  ),
                                ),
                              ),
                            ),
                            const Spacer(),
                            const _AppMark(),
                            const SizedBox(height: 20),
                            Text(
                              AppStrings.appName,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.title1,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppStrings.appTagline,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.secondaryLabel,
                              ),
                            ),
                            const Spacer(flex: 2),
                            _GoogleButton(
                              busy: state.isSubmitting,
                              onPressed: state.isSubmitting
                                  ? null
                                  : cubit.signInWithGoogle,
                            ),
                            const SizedBox(height: 12),
                            AppButton(
                              label: AppStrings.continueWithEmail,
                              icon: CupertinoIcons.mail,
                              expand: true,
                              onPressed: state.isSubmitting
                                  ? null
                                  : () => context.push('/sign-in/email'),
                            ),
                            const SizedBox(height: 16),
                            Center(
                              child: Pressable(
                                onTap: state.isSubmitting
                                    ? null
                                    : () => Navigator.of(context).maybePop(),
                                child: Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: Text(
                                    AppStrings.skipSignIn,
                                    style: AppTextStyles.body.copyWith(
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppStrings.termsNote,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.caption1.copyWith(
                                color: AppColors.secondaryLabel,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AppMark extends StatelessWidget {
  const _AppMark();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 104,
        height: 104,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x59FF6B2C),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        // Logo app (assets/branding), bo góc như icon trên màn hình chính.
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.asset(
            'assets/branding/icon_full.png',
            semanticLabel: AppStrings.appName,
            filterQuality: FilterQuality.medium,
          ),
        ),
      ),
    );
  }
}

/// Nút "Tiếp tục với Google": nền trắng, viền mảnh, chữ G nhiều màu.
class _GoogleButton extends StatelessWidget {
  const _GoogleButton({required this.busy, required this.onPressed});

  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onPressed == null && !busy ? 0.4 : 1,
      child: Pressable(
        onTap: onPressed,
        semanticLabel: AppStrings.continueWithGoogle,
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.secondaryGroupedBackground,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.separator),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (busy)
                const CupertinoActivityIndicator()
              else
                Text(
                  'G',
                  style: AppTextStyles.title3.copyWith(
                    color: const Color(0xFF4285F4),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  AppStrings.continueWithGoogle,
                  style: AppTextStyles.headline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
