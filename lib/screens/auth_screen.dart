import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme/theme.dart';
import '../core/state/app_state_provider.dart';
import '../utils/toast_helper.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLoginMode = true;
  final _emailOrPhoneController = TextEditingController();
  final _pinController = TextEditingController();
  final _confirmPinController = TextEditingController();
  
  // Registration state
  bool _otpSent = false;
  final _otpController = TextEditingController();
  String _generatedOtp = '';
  bool _otpVerified = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailOrPhoneController.dispose();
    _pinController.dispose();
    _confirmPinController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final input = _emailOrPhoneController.text.trim();
    if (input.isEmpty) {
      ToastHelper.showInfo(context, 'Please enter your Email or Mobile Number.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final appState = AppStateProvider.of(context);
      final otp = await appState.sendRegistrationOtp(input);
      if (!mounted) return;

      setState(() {
        _generatedOtp = otp;
        _otpSent = true;
        _isLoading = false;
      });

      final isEmail = input.contains('@');
      ToastHelper.showSuccess(
        context,
        isEmail ? 'Verification code sent to $input' : 'Verification code triggered via notification',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ToastHelper.showError(context, 'Failed to send OTP: $e');
    }
  }

  void _verifyOtp() {
    final code = _otpController.text.trim();
    if (code.isEmpty) {
      ToastHelper.showInfo(context, 'Please enter the 6-digit code.');
      return;
    }

    if (code == _generatedOtp) {
      setState(() {
        _otpVerified = true;
      });
      ToastHelper.showSuccess(context, 'Verification successful! Setup your PIN.');
    } else {
      ToastHelper.showError(context, 'Invalid verification code. Try again.');
    }
  }

  Future<void> _handleRegister() async {
    final emailOrPhone = _emailOrPhoneController.text.trim();
    final pin = _pinController.text;
    final confirmPin = _confirmPinController.text;

    if (pin.length < 4) {
      ToastHelper.showInfo(context, 'PIN must be at least 4 digits.');
      return;
    }

    if (pin != confirmPin) {
      ToastHelper.showError(context, 'PINs do not match.');
      return;
    }

    setState(() => _isLoading = true);
    final appState = AppStateProvider.of(context);
    final success = await appState.registerUser(emailOrPhone: emailOrPhone, pin: pin);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      ToastHelper.showSuccess(context, 'Registration successful!');
    } else {
      ToastHelper.showError(context, 'An account with this Email or Mobile Number already exists.');
    }
  }

  Future<void> _handleLogin() async {
    final emailOrPhone = _emailOrPhoneController.text.trim();
    final pin = _pinController.text;

    if (emailOrPhone.isEmpty) {
      ToastHelper.showInfo(context, 'Please enter your Email or Mobile Number.');
      return;
    }

    if (pin.isEmpty) {
      ToastHelper.showInfo(context, 'Please enter your PIN.');
      return;
    }

    setState(() => _isLoading = true);
    final appState = AppStateProvider.of(context);
    final success = await appState.loginUser(emailOrPhone: emailOrPhone, pin: pin);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      ToastHelper.showSuccess(context, 'Welcome back!');
    } else {
      ToastHelper.showError(context, 'Invalid credentials or PIN.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo/Branding
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(32),
                  child: Image.asset(
                    'assets/images/logo.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Madhuri's Kitchen",
                style: AppTypography.h2.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                'Catering & Tiffin Management',
                style: AppTypography.caption.copyWith(color: AppColors.textTertiary),
              ),
              const SizedBox(height: 32),

              // Form Card
              Container(
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: AppSpacing.borderRadiusLg,
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppShadows.md,
                ),
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: _isLoading
                    ? const SizedBox(
                        height: 250,
                        child: Center(
                          child: CircularProgressIndicator(color: AppColors.secondary),
                        ),
                      )
                    : (_isLoginMode ? _buildLoginForm() : _buildRegisterForm()),
              ),
              const SizedBox(height: 20),

              // Toggle Mode Button
              TextButton(
                onPressed: () {
                  setState(() {
                    _isLoginMode = !_isLoginMode;
                    _otpSent = false;
                    _otpVerified = false;
                    _emailOrPhoneController.clear();
                    _pinController.clear();
                    _confirmPinController.clear();
                    _otpController.clear();
                  });
                },
                child: Text(
                  _isLoginMode
                      ? "Don't have an account? Register here"
                      : 'Already have an account? Login here',
                  style: AppTypography.label.copyWith(color: AppColors.primary),
                ),
              ),
              const SizedBox(height: 32),
              
              // Powered By Text
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  text: 'Powered by\n',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textTertiary,
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                  children: const [
                    TextSpan(
                      text: 'Herambh Software Technologies and Solutions',
                      style: TextStyle(
                        color: Color(0xFF4BE277),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Login', style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
        const Divider(height: 24),
        
        Text('Email or Mobile Number', style: AppTypography.caption),
        const SizedBox(height: 6),
        TextFormField(
          controller: _emailOrPhoneController,
          style: AppTypography.bodyMedium,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            hintText: 'e.g. madhuri@kitchen.com or 9876543210',
            prefixIcon: Icon(Icons.person_outline_rounded),
          ),
        ),
        AppSpacing.vMd,

        Text('4-Digit Login PIN', style: AppTypography.caption),
        const SizedBox(height: 6),
        TextFormField(
          controller: _pinController,
          obscureText: true,
          style: AppTypography.bodyMedium,
          keyboardType: TextInputType.number,
          maxLength: 4,
          decoration: const InputDecoration(
            hintText: '••••',
            prefixIcon: Icon(Icons.lock_outline_rounded),
            counterText: '',
          ),
        ),
        AppSpacing.vLg,

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoginMode ? _handleLogin : null,
            child: const Text('Login'),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterForm() {
    if (!_otpSent) {
      // Step 1: Input Email/Mobile
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Register Account', style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
          const Divider(height: 24),
          Text(
            'We will send a 6-digit verification code to confirm your email address or mobile number.',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
          AppSpacing.vLg,
          
          Text('Email or Mobile Number', style: AppTypography.caption),
          const SizedBox(height: 6),
          TextFormField(
            controller: _emailOrPhoneController,
            style: AppTypography.bodyMedium,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              hintText: 'e.g. madhuri@kitchen.com or 9876543210',
              prefixIcon: Icon(Icons.contact_mail_outlined),
            ),
          ),
          AppSpacing.vLg,

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _sendOtp,
              child: const Text('Send Verification Code'),
            ),
          ),
        ],
      );
    }

    if (!_otpVerified) {
      // Step 2: Input OTP
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Verify Code', style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
          const Divider(height: 24),
          Text(
            'Enter the 6-digit code sent to ${_emailOrPhoneController.text.trim()}:',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
          AppSpacing.vLg,
          
          Text('Verification Code', style: AppTypography.caption),
          const SizedBox(height: 6),
          TextFormField(
            controller: _otpController,
            style: AppTypography.bodyMedium,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
              hintText: '123456',
              prefixIcon: Icon(Icons.security_rounded),
              counterText: '',
            ),
          ),
          AppSpacing.vLg,

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _verifyOtp,
              child: const Text('Verify & Proceed'),
            ),
          ),
          AppSpacing.vSm,
          Center(
            child: TextButton(
              onPressed: () => setState(() => _otpSent = false),
              child: const Text('Change Email/Mobile'),
            ),
          ),
        ],
      );
    }

    // Step 3: Setup PIN
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Setup Login PIN', style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
        const Divider(height: 24),
        Text(
          'Choose a secure 4-digit PIN for logging into your account.',
          style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        AppSpacing.vLg,
        
        Text('Choose PIN', style: AppTypography.caption),
        const SizedBox(height: 6),
        TextFormField(
          controller: _pinController,
          obscureText: true,
          style: AppTypography.bodyMedium,
          keyboardType: TextInputType.number,
          maxLength: 4,
          decoration: const InputDecoration(
            hintText: '••••',
            prefixIcon: Icon(Icons.lock_open_rounded),
            counterText: '',
          ),
        ),
        AppSpacing.vMd,

        Text('Confirm PIN', style: AppTypography.caption),
        const SizedBox(height: 6),
        TextFormField(
          controller: _confirmPinController,
          obscureText: true,
          style: AppTypography.bodyMedium,
          keyboardType: TextInputType.number,
          maxLength: 4,
          decoration: const InputDecoration(
            hintText: '••••',
            prefixIcon: Icon(Icons.lock_rounded),
            counterText: '',
          ),
        ),
        AppSpacing.vLg,

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _handleRegister,
            child: const Text('Complete Registration'),
          ),
        ),
      ],
    );
  }
}
