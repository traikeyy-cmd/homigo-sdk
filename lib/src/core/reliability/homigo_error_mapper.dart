import 'dart:async';

import '../network/homigo_api_models.dart';
import '../files/homigo_attachment_policy.dart';
import '../result/homigo_result.dart';
import 'homigo_cancellation.dart';
import 'homigo_network_resilience.dart';

abstract final class HomiGoErrorMapper {
  static HomiGoFailure map(Object error) {
    if (error is HomiGoAttachmentException) {
      return HomiGoFailure(
        code: 'attachment_${error.issue.name}',
        message: 'The selected attachment does not meet the requirements.',
        retryable: false,
        cause: error,
      );
    }

    if (error is HomiGoCancelledException) {
      return HomiGoFailure(
        code: 'cancelled',
        message: error.reason ?? 'Operation cancelled.',
        retryable: false,
        cause: error,
      );
    }

    if (error is HomiGoOfflineException) {
      return HomiGoFailure(
        code: 'offline',
        message: error.message,
        retryable: true,
        cause: error,
      );
    }

    if (error is TimeoutException) {
      return HomiGoFailure(
        code: 'timeout',
        message: 'The operation timed out.',
        retryable: true,
        cause: error,
      );
    }

    if (error is HomiGoApiException) {
      final retryable = switch (error.type) {
        HomiGoApiErrorType.network => true,
        HomiGoApiErrorType.timeout => true,
        HomiGoApiErrorType.server => true,
        _ => false,
      };

      return HomiGoFailure(
        code: error.type.name,
        message: error.message,
        retryable: retryable,
        statusCode: error.statusCode,
        cause: error.cause ?? error,
      );
    }

    return HomiGoFailure(
      code: 'unknown',
      message: 'An unexpected error occurred.',
      retryable: false,
      cause: error,
    );
  }

  /// Returns a stable localization key, never an exception or server payload.
  /// For ambiguous write failures the host must check the transaction status,
  /// not infer that the operation failed or offer blind automatic retries.
  static String userMessageKey(Object error, {bool isWrite = false}) {
    final failure = map(error);
    if (isWrite &&
        const {
          'network',
          'timeout',
          'server',
          'cancelled',
          'unknown',
        }.contains(failure.code)) {
      return 'homigo_error_check_operation_status';
    }
    return 'homigo_error_${failure.code}';
  }

  static Future<HomiGoResult<T>> guard<T>(Future<T> Function() action) async {
    try {
      final result = await action();

      return HomiGoResult<T>.success(result);
    } catch (error) {
      return HomiGoResult<T>.failure(map(error));
    }
  }
}
