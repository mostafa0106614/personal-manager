import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:test1/core/network/api_error_handler.dart';

class ProfileLoadStatus extends StatelessWidget {
  final Object? error;
  final VoidCallback? onRetry;

  const ProfileLoadStatus({super.key, this.error, this.onRetry});

  @override
  Widget build(BuildContext context) {
    if (error == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: LinearProgressIndicator(),
      );
    }
    final failure = error;
    final message = failure is DioException
        ? ApiErrorHandler.handle(failure)
        : 'Unable to load profile';
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(child: Text(message)),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
