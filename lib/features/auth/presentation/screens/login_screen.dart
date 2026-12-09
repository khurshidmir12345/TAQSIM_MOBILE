import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/models/country_phone.dart';
import '../../../../core/widgets/country_phone_input.dart';
import '../../../../core/widgets/otp_input.dart';
import '../../../../core/widgets/policy_links_hint.dart';
import '../../../../core/widgets/social_auth_section.dart';
import '../../../../core/widgets/taqsim_logo_asset.dart';
import '../../domain/providers/auth_provider.dart';

const _uz = AppCountries.uz;
const _minPasswordLength = 8;
const _resendSeconds = 60;

/// Kirish qadamlari. Alohida "ro'yxatdan o'tish" yo'q: raqam bazada
/// bo'lmasa SMS kod tasdiqlangach server foydalanuvchini o'zi yaratadi.
enum _Step { phone, password, code, setPassword }

/// Yagona kirish ekrani: telefon → (parol yoki SMS kod) → ixtiyoriy parol.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _repeatPasswordController = TextEditingController();
  final _otpKey = GlobalKey<OtpInputState>();

  _Step _step = _Step.phone;
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  // Bir raqamga qayta-qayta SMS ketmasin: kod yaqinda yuborilgan bo'lsa,
  // "Davom etish" darhol kod qadamiga o'tadi.
  String? _codePhone;
  DateTime? _codeSentAt;
  int _resendLeft = 0;
  Timer? _timer;

  static final _maskDigits = _uz.phoneMask
      .split('')
      .where((c) => c == 'X')
      .length;

  String get _digits => _phoneController.text.replaceAll(RegExp(r'\D'), '');
  bool get _phoneComplete => _digits.length == _maskDigits;
  String get _fullPhone => _uz.dialCode + _digits;
  String get _displayPhone => '${_uz.dialCode} ${_phoneController.text}';

  @override
  void initState() {
    super.initState();
    for (final c in [
      _phoneController,
      _passwordController,
      _newPasswordController,
      _repeatPasswordController,
    ]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _phoneController.dispose();
    _passwordController.dispose();
    _newPasswordController.dispose();
    _repeatPasswordController.dispose();
    super.dispose();
  }

  // ─── Qadamlar ──────────────────────────────────────────────────────────

  void _go(_Step step) {
    HapticFeedback.selectionClick();
    setState(() {
      _step = step;
      _error = null;
      _obscure = true;
    });
  }

  void _fail() {
    setState(() => _error = ref.read(authProvider).error);
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// 1-qadam: paroli bor odamdan parol, qolganlarga SMS kod.
  Future<void> _continueWithPhone() => _run(() async {
    final result = await ref.read(authProvider.notifier).checkPhone(_fullPhone);
    if (!mounted) return;
    if (result == null) return _fail();

    if (result.exists && result.hasPassword) {
      _go(_Step.password);
    } else {
      await _sendCode();
    }
  });

  Future<void> _sendCode({bool force = false}) async {
    final recentlySent =
        _codePhone == _fullPhone &&
        _codeSentAt != null &&
        DateTime.now().difference(_codeSentAt!).inSeconds < _resendSeconds;

    if (!recentlySent || force) {
      final ok = await ref.read(authProvider.notifier).sendCode(_fullPhone);
      if (!mounted) return;
      if (!ok) return _fail();

      _codePhone = _fullPhone;
      _codeSentAt = DateTime.now();
      _startCountdown();
    }

    _go(_Step.code);
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _resendLeft = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _resendLeft--);
      if (_resendLeft <= 0) t.cancel();
    });
  }

  Future<void> _loginWithPassword() => _run(() async {
    final ok = await ref
        .read(authProvider.notifier)
        .login(phone: _fullPhone, password: _passwordController.text);
    if (!mounted) return;
    if (!ok) return _fail();
    await _openApp();
  });

  Future<void> _verifyCode(String code) => _run(() async {
    final result = await ref
        .read(authProvider.notifier)
        .verifyCode(phone: _fullPhone, code: code);
    if (!mounted) return;
    if (result == null) {
      _fail();
      _otpKey.currentState?.clear();
      return;
    }
    // Tizimga kirdi (token saqlandi). Parol — ixtiyoriy oxirgi qadam.
    _go(_Step.setPassword);
  });

  Future<void> _savePassword() => _run(() async {
    final ok = await ref
        .read(authProvider.notifier)
        .changePassword(newPassword: _newPasswordController.text);
    if (!mounted) return;
    if (!ok) return _fail();
    await _finishCodeSignIn();
  });

  Future<void> _skipPassword() => _run(_finishCodeSignIn);

  Future<void> _finishCodeSignIn() async {
    ref.read(authProvider.notifier).completeSignIn();
    await _openApp();
  }

  Future<void> _openApp() async {
    await ref.read(shopProvider.notifier).loadShops();
    if (!mounted) return;
    final shops = ref.read(shopProvider).shops;
    context.go(shops.isEmpty ? '/shop-create' : '/shell');
  }

  /// Orqaga: parol/kod → telefon. Parol qo'yish qadamida orqaga yo'q —
  /// foydalanuvchi allaqachon tizimda, "Keyinroq" bilan chiqadi.
  void _back() {
    if (_step == _Step.password || _step == _Step.code) {
      _passwordController.clear();
      _go(_Step.phone);
    }
  }

  // ─── UI ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final canGoBack = _step == _Step.password || _step == _Step.code;

    return PopScope(
      canPop: _step == _Step.phone,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 56,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: canGoBack
                      ? IconButton(
                          icon: const Icon(Icons.arrow_back_rounded),
                          onPressed: _back,
                        )
                      : null,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0.06, 0),
                          end: Offset.zero,
                        ).animate(anim),
                        child: child,
                      ),
                    ),
                    child: KeyedSubtree(
                      key: ValueKey(_step),
                      child: switch (_step) {
                        _Step.phone => _buildPhone(),
                        _Step.password => _buildPassword(),
                        _Step.code => _buildCode(),
                        _Step.setPassword => _buildSetPassword(),
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhone() {
    final s = S.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Brand(),
        const SizedBox(height: 36),
        _Heading(title: s.authPhoneTitle),
        const SizedBox(height: 24),
        CountryPhoneInput(phoneController: _phoneController),
        _ErrorText(_error),
        const SizedBox(height: 20),
        const PolicyLinksHint(),
        const SizedBox(height: 12),
        _PrimaryButton(
          label: s.onboardingContinue,
          enabled: _phoneComplete,
          busy: _busy,
          onTap: _continueWithPhone,
        ),
        const SizedBox(height: 8),
        // Google / Apple / Telegram — o'zgarishsiz.
        SocialAuthSection(onAuthenticated: _openApp),
      ],
    );
  }

  Widget _buildPassword() {
    final s = S.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(title: s.authPasswordTitle),
        const SizedBox(height: 12),
        _PhoneChip(phone: _displayPhone, onEdit: _back),
        const SizedBox(height: 24),
        _PasswordField(
          controller: _passwordController,
          hint: s.password,
          obscure: _obscure,
          autofocus: true,
          onToggle: () => setState(() => _obscure = !_obscure),
          onSubmitted: _passwordController.text.isNotEmpty
              ? _loginWithPassword
              : null,
        ),
        _ErrorText(_error),
        const SizedBox(height: 20),
        _PrimaryButton(
          label: s.loginButton,
          enabled: _passwordController.text.isNotEmpty,
          busy: _busy,
          onTap: _loginWithPassword,
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _busy ? null : () => _run(_sendCode),
          child: Text(
            s.authLoginWithCode,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildCode() {
    final s = S.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(
          title: s.authCodeTitle,
          subtitle: s.authCodeSentTo(_displayPhone),
        ),
        const SizedBox(height: 32),
        OtpInput(key: _otpKey, onCompleted: _verifyCode),
        _ErrorText(_error, center: true),
        const SizedBox(height: 24),
        if (_busy)
          const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          )
        else
          Center(
            child: _resendLeft > 0
                ? Text(
                    s.resendIn('0:${_resendLeft.toString().padLeft(2, '0')}'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  )
                : TextButton.icon(
                    onPressed: () => _run(() => _sendCode(force: true)),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(s.resendCode),
                  ),
          ),
        const SizedBox(height: 4),
        Center(
          child: TextButton(
            onPressed: _busy ? null : _back,
            child: Text(
              s.authChangeNumber,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSetPassword() {
    final s = S.of(context);
    final pass = _newPasswordController.text;
    final repeat = _repeatPasswordController.text;
    final tooShort = pass.isNotEmpty && pass.length < _minPasswordLength;
    final mismatch = repeat.isNotEmpty && repeat != pass;
    final valid = pass.length >= _minPasswordLength && repeat == pass;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: _SuccessBadge()),
        const SizedBox(height: 20),
        _Heading(
          title: s.setPasswordTitle,
          subtitle: s.authSetPasswordSubtitle,
        ),
        const SizedBox(height: 24),
        _PasswordField(
          controller: _newPasswordController,
          hint: s.password,
          obscure: _obscure,
          onToggle: () => setState(() => _obscure = !_obscure),
          helper: tooShort ? s.passwordMinHint : null,
        ),
        const SizedBox(height: AppSpacing.md),
        _PasswordField(
          controller: _repeatPasswordController,
          hint: s.authRepeatPassword,
          obscure: _obscure,
          onSubmitted: valid ? _savePassword : null,
          helper: mismatch ? s.authPasswordsMismatch : null,
        ),
        _ErrorText(_error),
        const SizedBox(height: 20),
        _PrimaryButton(
          label: s.authSave,
          enabled: valid,
          busy: _busy,
          onTap: _savePassword,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _busy ? null : _skipPassword,
          child: Text(
            s.authLater,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Kichik qismlar ──────────────────────────────────────────────────────────

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.18),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const TaqsimLogoAsset(),
        ),
        const SizedBox(height: 12),
        Text(
          AppConstants.appName,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.brightness == Brightness.dark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
              height: 1.45,
            ),
          ),
        ],
      ],
    );
  }
}

class _PhoneChip extends StatelessWidget {
  const _PhoneChip({required this.phone, required this.onEdit});

  final String phone;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Material(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(50),
        child: InkWell(
          borderRadius: BorderRadius.circular(50),
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.phone_iphone_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  phone,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.edit_rounded,
                  size: 15,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.controller,
    required this.hint,
    required this.obscure,
    this.onToggle,
    this.onSubmitted,
    this.helper,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final VoidCallback? onToggle;
  final VoidCallback? onSubmitted;
  final String? helper;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      autofocus: autofocus,
      textInputAction: onSubmitted != null
          ? TextInputAction.done
          : TextInputAction.next,
      onSubmitted: (_) => onSubmitted?.call(),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.lock_outline_rounded),
        errorText: helper,
        suffixIcon: onToggle == null
            ? null
            : IconButton(
                icon: Icon(
                  obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                ),
                onPressed: onToggle,
              ),
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message, {this.center = false});

  final String? message;
  final bool center;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        mainAxisAlignment: center
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 16,
            color: AppColors.error,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              message!,
              style: const TextStyle(
                color: AppColors.error,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccessBadge extends StatelessWidget {
  const _SuccessBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.check_rounded,
        size: 34,
        color: AppColors.success,
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.enabled,
    required this.busy,
    required this.onTap,
  });

  final String label;
  final bool enabled;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: enabled && !busy ? onTap : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.35),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
          ),
        ),
        child: busy
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}
