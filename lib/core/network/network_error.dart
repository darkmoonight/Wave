import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/i18n/tr.dart';

/// Localized message for UI error surfaces; logs unexpected non-network errors.
String userErrorMessage(Object? error) {
  if (error is DioException ||
      error is TimeoutException ||
      error is SocketException) {
    return networkErrorMessage(error);
  }
  Log.e('ui', 'userError', error);
  return 'error'.tr;
}

/// Maps a network [error] to a localized user-facing message.
///
/// Pass [hasNetwork] when the caller already knows connectivity status; when
/// omitted, DNS/connection failures default to [networkDnsError] for host-lookup
/// errors and [noInternet] otherwise.
String networkErrorMessage(Object? error, {bool? hasNetwork}) {
  if (error is TimeoutException) return 'networkTimeout'.tr;
  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return 'networkTimeout'.tr;
      case DioExceptionType.badResponse:
        final code = error.response?.statusCode;
        if (code != null && code >= 400) return 'serverError'.tr;
        return 'error'.tr;
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        return _connectionMessage(error.error ?? error, hasNetwork: hasNetwork);
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
        return 'error'.tr;
    }
  }
  return _connectionMessage(error, hasNetwork: hasNetwork);
}

String _connectionMessage(Object? error, {bool? hasNetwork}) {
  if (_isDnsFailure(error)) {
    if (hasNetwork == false) return 'noInternet'.tr;
    return 'networkDnsError'.tr;
  }
  if (_isConnectionFailure(error)) {
    if (hasNetwork == true) return 'networkDnsError'.tr;
    return 'noInternet'.tr;
  }
  return 'error'.tr;
}

bool _isDnsFailure(Object? error) {
  if (error is DioException) return _isDnsFailure(error.error);
  if (error is SocketException) {
    final msg = error.message.toLowerCase();
    return msg.contains('failed host lookup') ||
        msg.contains('name or service not known') ||
        msg.contains('nodename nor servname') ||
        error.osError?.errorCode == 7; // EAI_NONAME on Linux/Android
  }
  final text = error?.toString().toLowerCase() ?? '';
  return text.contains('failed host lookup') ||
      text.contains('name or service not known');
}

bool _isConnectionFailure(Object? error) {
  if (error is DioException) {
    return error.type == DioExceptionType.connectionError ||
        _isConnectionFailure(error.error);
  }
  if (error is SocketException) return true;
  if (error is HttpException) return true;
  final text = error?.toString().toLowerCase() ?? '';
  return text.contains('connection refused') ||
      text.contains('network is unreachable') ||
      text.contains('connection reset');
}

/// True when [error] is a DNS / host-lookup failure that will affect every host.
bool isDnsLookupFailure(Object? error) => _isDnsFailure(error);
