import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';

class NetworkController extends GetxController {
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  final RxBool isConnected = true.obs;
  bool isDialogShowing = false;
  bool _hasEverDisconnected = false;

  @override
  void onInit() {
    super.onInit();
    _checkInitialConnectivity();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }

  Future<void> _checkInitialConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      _updateConnectionStatus(result);
    } catch (e) {
      debugPrint('Initial connectivity check error: $e');
    }
  }

  void _updateConnectionStatus(List<ConnectivityResult> connectivityResult) {
    final bool offline = connectivityResult.contains(ConnectivityResult.none) ||
        (connectivityResult.length == 1 && connectivityResult.first == ConnectivityResult.none);

    isConnected.value = !offline;

    if (offline) {
      _hasEverDisconnected = true;
      if (!isDialogShowing) {
        isDialogShowing = true;
        _showNoInternetDialog();
      }
    } else {
      if (isDialogShowing) {
        isDialogShowing = false;
        if (Get.isDialogOpen == true) {
          Get.back();
        }
      }

      if (_hasEverDisconnected) {
        _hasEverDisconnected = false;
        // Show subtle "Back Online" pill
        if (Get.context != null) {
          Get.rawSnackbar(
            snackPosition: SnackPosition.TOP,
            backgroundColor: const Color(0xFF059669),
            borderRadius: 14,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            duration: const Duration(seconds: 2),
            messageText: Row(
              children: const [
                Icon(Icons.wifi_rounded, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Text(
                  'Back Online',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5),
                ),
              ],
            ),
          );
        }
      }
    }
  }

  void _showNoInternetDialog() {
    Get.dialog(
      PopScope(
        canPop: false,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.wifi_off_rounded, size: 100, color: AppColors.primaryPurple),
                  const SizedBox(height: 24),
                  Text(
                    'No Internet Connection',
                    style: AppTextStyles.extraBold.copyWith(fontSize: 22, color: AppColors.darkText),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Please check your internet connection and try again.',
                    style: AppTextStyles.medium.copyWith(color: AppColors.hintText, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        final result = await _connectivity.checkConnectivity();
                        if (!result.contains(ConnectivityResult.none)) {
                          isDialogShowing = false;
                          Get.back();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryPurple,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        'Try Again',
                        style: AppTextStyles.bold.copyWith(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      barrierDismissible: false,
      useSafeArea: false,
    );
  }

  @override
  void onClose() {
    _connectivitySubscription.cancel();
    super.onClose();
  }
}
