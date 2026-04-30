import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

abstract class MyToast {
  static void success(String message) {
    toastification.show(
      title: const Text('Success'),
      description: Text(message),
      type: ToastificationType.success,
      style: ToastificationStyle.minimal,
      autoCloseDuration: const Duration(seconds: 5),
      alignment: Alignment.bottomRight,
      showProgressBar: false,
    );
  }

  static void error(String message) {
    toastification.show(
      title: const Text('Error'),
      description: Text(message),
      type: ToastificationType.error,
      style: ToastificationStyle.minimal,
      autoCloseDuration: const Duration(seconds: 5),
      alignment: Alignment.bottomRight,
      showProgressBar: false,
    );
  }

  static void warning(String message) {
    toastification.show(
      title: const Text('Warning'),
      description: Text(message),
      type: ToastificationType.warning,
      style: ToastificationStyle.minimal,
      autoCloseDuration: const Duration(seconds: 5),
      alignment: Alignment.bottomRight,
      showProgressBar: false,
    );
  }

  static void info(String message) {
    toastification.show(
      title: const Text('Info'),
      description: Text(message),
      type: ToastificationType.info,
      style: ToastificationStyle.minimal,
      autoCloseDuration: const Duration(seconds: 5),
      alignment: Alignment.bottomRight,
      showProgressBar: false,
    );
  }
}
