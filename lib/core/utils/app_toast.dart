import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

class AppToast {
  static void _show({
    required BuildContext context,
    required String message,
    required ToastificationType type,
  }) {
    toastification.show(
      context: context,
      type: type,
      title: Text(message),
      style: ToastificationStyle.flatColored,
      alignment: Alignment.topCenter,
      autoCloseDuration: const Duration(seconds: 4),
      showProgressBar: true,
      closeOnClick: false,
      dragToClose: true,
    );
  }

  static void showError({
    required BuildContext context,
    required String message,
  }) {
    _show(context: context, message: message, type: ToastificationType.error);
  }

  static void showSuccess({
    required BuildContext context,
    required String message,
  }) {
    _show(context: context, message: message, type: ToastificationType.success);
  }

  static void showWarning({
    required BuildContext context,
    required String message,
  }) {
    _show(context: context, message: message, type: ToastificationType.warning);
  }

  static void showInfo({
    required BuildContext context,
    required String message,
  }) {
    _show(context: context, message: message, type: ToastificationType.info);
  }
}
