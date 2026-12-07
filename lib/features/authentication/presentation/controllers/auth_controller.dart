import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/errors/exception_handler.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../data/models/auth_user_model.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/signup_usecase.dart';
import '../../domain/usecases/verify_email_usecase.dart';
import '../../domain/usecases/resend_otp_usecase.dart';
import '../../domain/usecases/forget_password_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/custom_popup.dart';
import '../../../../core/utils/session_manager.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';

class AuthController extends GetxController {
  final loginFormKey = GlobalKey<FormState>();
  final signupFormKey = GlobalKey<FormState>();
  final forgetPasswordFormKey = GlobalKey<FormState>();
  final resetPasswordFormKey = GlobalKey<FormState>();

  // Login controllers
  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();

  // Signup controllers
  final signupNameController = TextEditingController();
  final signupEmailController = TextEditingController();
  final signupPhoneController = TextEditingController();
  final signupPasswordController = TextEditingController();
  final signupConfirmPasswordController = TextEditingController();
  final signupAddressController = TextEditingController();

  // OTP controller
  final otpController = TextEditingController();

  // Forget Password controller
  final forgetPasswordEmailController = TextEditingController();

  // Reset Password controllers
  final resetTokenController = TextEditingController();
  final resetNewPasswordController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool isGoogleLoading = false.obs;
  final RxBool isPasswordVisible = false.obs;
  final RxBool isConfirmPasswordVisible = false.obs;
  final RxBool termsAccepted = false.obs;

  // OTP Timer fields
  final RxInt resendTimer = 60.obs;
  final RxBool isResendEnabled = false.obs;
  Timer? _timer;

  String? currentBuyerId;

  void startResendTimer() {
    _timer?.cancel();
    resendTimer.value = 60;
    isResendEnabled.value = false;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendTimer.value > 0) {
        resendTimer.value--;
      } else {
        isResendEnabled.value = true;
        _timer?.cancel();
      }
    });
  }

  late final LoginUseCase _loginUseCase;
  late final SignupUseCase _signupUseCase;
  late final VerifyEmailUseCase _verifyEmailUseCase;
  late final ResendOtpUseCase _resendOtpUseCase;
  late final ForgetPasswordUseCase _forgetPasswordUseCase;
  late final ResetPasswordUseCase _resetPasswordUseCase;

  @override
  void onInit() {
    super.onInit();
    final apiClient = ApiClient();
    final remoteDataSource = AuthRemoteDataSourceImpl(apiClient);
    final repository = AuthRepositoryImpl(remoteDataSource);
    
    _loginUseCase = LoginUseCase(repository);
    _signupUseCase = SignupUseCase(repository);
    _verifyEmailUseCase = VerifyEmailUseCase(repository);
    _resendOtpUseCase = ResendOtpUseCase(repository);
    _forgetPasswordUseCase = ForgetPasswordUseCase(repository);
    _resetPasswordUseCase = ResetPasswordUseCase(repository);
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  void toggleTerms() {
    termsAccepted.value = !termsAccepted.value;
  }

  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) return;
    
    final email = loginEmailController.text.trim();
    final password = loginPasswordController.text;

    try {
      isLoading.value = true;
      final user = await _loginUseCase.execute(email, password);
      
      await SessionManager.saveSession(user.id, user.email, user.fullName, token: user.token);
      await SessionManager.fetchUserAddressFromBackend();
      if (Get.isRegistered<ProfileController>()) {
        Get.find<ProfileController>().fetchBuyerProfile();
      }
      Get.offAllNamed(AppRoutes.mainLayout);
      
    } catch (e) {
      final error = ExceptionHandler.handle(e);
      CustomPopup.showToast('Login Failed', error.message, isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginWithGoogle() async {
    if (isLoading.value || isGoogleLoading.value) return;

    try {
      isGoogleLoading.value = true;

      final googleSignIn = GoogleSignIn(
        scopes: const ['email', 'profile'],
        serverClientId: ApiEndpoints.googleServerClientId,
      );

      // Force account picker so all device Google accounts are shown
      await googleSignIn.signOut();
      final account = await googleSignIn.signIn();
      if (account == null) {
        return; // User dismissed the account picker
      }

      final auth = await account.authentication;
      final idToken = auth.idToken;
      if (idToken == null || idToken.isEmpty) {
        CustomPopup.showToast(
          'Google Sign-In Failed',
          'Could not verify Google account. Please check SHA-1 configuration.',
          isError: true,
        );
        return;
      }

      final response = await ApiClient().dio.post(
        ApiEndpoints.googleLoginBuyer,
        data: {'idToken': idToken},
      );

      final data = response.data;
      if (data is! Map<String, dynamic> || data['success'] == false) {
        final msg = (data is Map && data['message'] != null)
            ? data['message'].toString()
            : 'Google login failed. Please try again.';
        CustomPopup.showToast('Google Sign-In Failed', msg, isError: true);
        return;
      }

      final parsed = AuthUserModel.fromJson(data);
      final token = parsed.token;
      if (token == null || token.isEmpty) {
        CustomPopup.showToast(
          'Google Sign-In Failed',
          'Missing authentication token from server.',
          isError: true,
        );
        return;
      }

      await SessionManager.saveSession(
        parsed.id,
        parsed.email.isNotEmpty ? parsed.email : account.email,
        parsed.fullName.isNotEmpty
            ? parsed.fullName
            : (account.displayName ?? 'USHU User'),
        token: token,
      );
      await SessionManager.fetchUserAddressFromBackend();
      if (Get.isRegistered<ProfileController>()) {
        Get.find<ProfileController>().fetchBuyerProfile();
      }
      Get.offAllNamed(AppRoutes.mainLayout);
    } catch (e) {
      final error = ExceptionHandler.handle(e);
      CustomPopup.showToast('Google Sign-In Failed', error.message, isError: true);
    } finally {
      isGoogleLoading.value = false;
    }
  }

  Future<void> signup() async {
    if (!signupFormKey.currentState!.validate()) return;
    if (!termsAccepted.value) {
      CustomPopup.showToast('Notice', 'Please accept Terms and Conditions', isError: true);
      return;
    }
    if (signupPasswordController.text != signupConfirmPasswordController.text) {
      CustomPopup.showToast('Notice', 'Passwords do not match', isError: true);
      return;
    }

    final cleanPhone = signupPhoneController.text.replaceAll(RegExp(r'\D'), '');
    if (cleanPhone.length != 11) {
      CustomPopup.showToast('Validation Error', 'Phone number must be exactly 11 digits (e.g. 03001234567)', isError: true);
      return;
    }

    try {
      isLoading.value = true;
      
      final user = await _signupUseCase.execute(
        fullName: signupNameController.text.trim(),
        email: signupEmailController.text.trim(),
        phone: cleanPhone,
        password: signupPasswordController.text,
        confirmPassword: signupConfirmPasswordController.text,
        address: signupAddressController.text.trim(),
      );

      currentBuyerId = user.id;
      if (user.token != null && user.token!.isNotEmpty) {
        await SessionManager.saveSession(user.id, user.email, user.fullName, token: user.token);
      }
      Get.toNamed(AppRoutes.otp);
    } catch (e) {
      final error = ExceptionHandler.handle(e);
      CustomPopup.showToast('Signup Failed', error.message, isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyEmail() async {
    final otp = otpController.text.trim();
    if (otp.isEmpty) {
      CustomPopup.showToast('Notice', 'Please enter the OTP code', isError: true);
      return;
    }
    if (currentBuyerId == null || currentBuyerId!.isEmpty) {
      currentBuyerId = SessionManager.userId;
    }
    if (currentBuyerId == null || currentBuyerId!.isEmpty) {
      CustomPopup.showToast('Error', 'Missing buyer reference. Please login or signup again.', isError: true);
      return;
    }

    try {
      isLoading.value = true;
      await _verifyEmailUseCase.execute(currentBuyerId!, otp);

      // Perform direct auto-login using signup credentials
      if (signupEmailController.text.trim().isNotEmpty && signupPasswordController.text.isNotEmpty) {
        try {
          final user = await _loginUseCase.execute(
            signupEmailController.text.trim(),
            signupPasswordController.text,
          );
          await SessionManager.saveSession(user.id, user.email, user.fullName, token: user.token);
          if (Get.isRegistered<ProfileController>()) {
            Get.find<ProfileController>().fetchBuyerProfile();
          }
        } catch (_) {}
      }

      otpController.clear();
      Get.offAllNamed(AppRoutes.mainLayout);
    } catch (e) {
      final error = ExceptionHandler.handle(e);
      CustomPopup.showToast('Verification Failed', error.message.isNotEmpty ? error.message : 'Invalid OTP code. Please check and try again.', isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendOtp() async {
    if (!isResendEnabled.value && resendTimer.value > 0) return;

    if (currentBuyerId == null || currentBuyerId!.isEmpty) {
      currentBuyerId = SessionManager.userId;
    }
    if (currentBuyerId == null || currentBuyerId!.isEmpty) {
      CustomPopup.showError('Oops!', 'Missing buyer reference.');
      return;
    }

    try {
      isLoading.value = true;
      
      await _resendOtpUseCase.execute(currentBuyerId!);

      CustomPopup.showSuccess('Success!', 'OTP has been resent to your email.');
      startResendTimer();
    } catch (e) {
      final error = ExceptionHandler.handle(e);
      CustomPopup.showError('Error', error.message.isNotEmpty ? error.message : 'Could not resend OTP. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> forgetPassword() async {
    if (!forgetPasswordFormKey.currentState!.validate()) return;
    
    final email = forgetPasswordEmailController.text.trim();
    if (email.isEmpty) {
      CustomPopup.showError('Oops!', 'Please enter your email');
      return;
    }

    try {
      isLoading.value = true;
      
      await _forgetPasswordUseCase.execute(email);

      forgetPasswordEmailController.clear();
      
      // Navigate back to Login screen
      Get.offAllNamed(AppRoutes.login);
      
      // Show professional popup
      CustomPopup.showSuccess(
        'Email Sent Successfully',
        'A password reset link has been sent to your email address. Please check your inbox and click the link to create a new password.',
      );
    } catch (e) {
      final error = ExceptionHandler.handle(e);
      CustomPopup.showError('Oops!', error.message);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resetPassword() async {
    if (!resetPasswordFormKey.currentState!.validate()) return;
    
    try {
      isLoading.value = true;
      
      await _resetPasswordUseCase.execute(
        resetTokenController.text.trim(),
        resetNewPasswordController.text,
      );

      CustomPopup.showSuccess('Success!', 'Password has been reset successfully. Please login.');
      
      resetTokenController.clear();
      resetNewPasswordController.clear();
      
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      final error = ExceptionHandler.handle(e);
      CustomPopup.showError('Oops!', error.message);
    } finally {
      isLoading.value = false;
    }
  }

  void navigateToSignup() {
    Get.toNamed(AppRoutes.signup);
  }

  void navigateToLogin() {
    Get.back();
  }
  
  void navigateToForgetPassword() {
    Get.toNamed(AppRoutes.forgetPassword);
  }

  @override
  void onClose() {
    _timer?.cancel();
    loginEmailController.dispose();
    loginPasswordController.dispose();
    signupNameController.dispose();
    signupEmailController.dispose();
    signupPhoneController.dispose();
    signupPasswordController.dispose();
    signupConfirmPasswordController.dispose();
    signupAddressController.dispose();
    otpController.dispose();
    forgetPasswordEmailController.dispose();
    resetTokenController.dispose();
    resetNewPasswordController.dispose();
    super.onClose();
  }
}
