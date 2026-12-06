import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/widgets/app_button.dart';
import 'package:volleyball_finder/core/widgets/form_widgets.dart';
import 'package:volleyball_finder/core/widgets/inset_group.dart';
import 'package:volleyball_finder/core/widgets/pressable.dart';
import 'package:volleyball_finder/features/auth/domain/auth_repository.dart';
import 'package:volleyball_finder/features/auth/presentation/auth_error_message.dart';
import 'package:volleyball_finder/features/auth/presentation/cubit/sign_in_cubit.dart';

/// Đăng nhập hoặc tạo tài khoản bằng email/mật khẩu.
class EmailAuthScreen extends StatelessWidget {
  const EmailAuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignInCubit(authRepository: getIt<AuthRepository>()),
      child: const _EmailAuthView(),
    );
  }
}

class _EmailAuthView extends StatefulWidget {
  const _EmailAuthView();

  @override
  State<_EmailAuthView> createState() => _EmailAuthViewState();
}

class _EmailAuthViewState extends State<_EmailAuthView> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _showPassword = false;

  /// Lỗi kiểm tra ở phía app (trước khi gửi lên Firebase).
  String? _inputError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final error = _validate();
    setState(() => _inputError = error);
    if (error != null) return;
    final cubit = context.read<SignInCubit>();
    if (_register) {
      cubit.register(_name.text, _email.text, _password.text);
    } else {
      cubit.signInWithEmail(_email.text, _password.text);
    }
  }

  String? _validate() {
    if (_register && _name.text.trim().isEmpty) {
      return AppStrings.emptyNameInput;
    }
    if (!isValidEmail(_email.text)) return AppStrings.invalidEmailInput;
    if (_password.text.length < 6) return AppStrings.shortPasswordInput;
    return null;
  }

  void _forgotPassword() {
    if (!isValidEmail(_email.text)) {
      setState(() => _inputError = AppStrings.enterEmailFirst);
      return;
    }
    setState(() => _inputError = null);
    context.read<SignInCubit>().sendPasswordReset(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SignInCubit, SignInState>(
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        switch (state.status) {
          case SignInStatus.success:
            // Đóng màn email và màn chào mừng phía dưới.
            final navigator = Navigator.of(context);
            navigator.pop();
            navigator.maybePop();
          case SignInStatus.resetSent:
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(content: Text(AppStrings.resetPasswordSent)),
              );
          case SignInStatus.failure:
            setState(() => _inputError = state.error?.message);
          case SignInStatus.idle:
          case SignInStatus.submitting:
            break;
        }
      },
      builder: (context, state) {
        final busy = state.isSubmitting;
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(AppIcons.back),
              onPressed: busy ? null : () => Navigator.of(context).maybePop(),
            ),
            title: Text(_register ? AppStrings.register : AppStrings.signIn),
          ),
          body: SafeArea(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                AppSegmented(
                  labels: const [AppStrings.signIn, AppStrings.register],
                  selectedIndex: _register ? 1 : 0,
                  onChanged: busy
                      ? (_) {}
                      : (i) => setState(() {
                          _register = i == 1;
                          _inputError = null;
                        }),
                ),
                const SizedBox(height: 24),
                InsetGroup(
                  children: [
                    if (_register)
                      FormFieldRow(
                        label: AppStrings.nameLabel,
                        controller: _name,
                        hintText: AppStrings.nameHint,
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const [AutofillHints.name],
                        enabled: !busy,
                      ),
                    FormFieldRow(
                      label: AppStrings.emailLabel,
                      controller: _email,
                      hintText: AppStrings.emailHint,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      enabled: !busy,
                    ),
                    FormFieldRow(
                      label: AppStrings.passwordLabel,
                      controller: _password,
                      hintText: AppStrings.passwordHint,
                      obscureText: !_showPassword,
                      textInputAction: TextInputAction.done,
                      autofillHints: [
                        _register
                            ? AutofillHints.newPassword
                            : AutofillHints.password,
                      ],
                      onSubmitted: (_) => _submit(),
                      enabled: !busy,
                      trailing: IconButton(
                        tooltip: _showPassword
                            ? 'Ẩn mật khẩu'
                            : 'Hiện mật khẩu',
                        icon: Icon(
                          _showPassword
                              ? CupertinoIcons.eye_slash
                              : CupertinoIcons.eye,
                          size: 20,
                          color: AppColors.secondaryLabel,
                        ),
                        onPressed: () =>
                            setState(() => _showPassword = !_showPassword),
                      ),
                    ),
                  ],
                ),
                if (_inputError != null) ...[
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      _inputError!,
                      style: AppTextStyles.footnote.copyWith(
                        color: AppColors.red,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                busy
                    ? const SizedBox(
                        height: 50,
                        child: Center(child: CupertinoActivityIndicator()),
                      )
                    : AppButton(
                        label: _register
                            ? AppStrings.register
                            : AppStrings.signIn,
                        expand: true,
                        onPressed: _submit,
                      ),
                if (!_register) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: Pressable(
                      onTap: busy ? null : _forgotPassword,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Text(
                          AppStrings.forgotPassword,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
