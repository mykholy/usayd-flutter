import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../common/models/failure.dart';
import 'problem_details_exception.dart';

/// Maps transport and RFC 7807 errors onto [Failure] (data layer only).
Failure mapToFailure(Object error) {
  if (error is Failure) return error;
  if (error is SocketException ||
      error is http.ClientException ||
      error is TimeoutException) {
    return const Failure.offline();
  }
  if (error is ProblemDetailsException) {
    final code = error.code.isEmpty ? 'SERVER_ERROR' : error.code;
    final kind = switch (error.status) {
      401 => FailureKind.unauthenticated,
      403 => FailureKind.forbidden,
      409 || 412 => FailureKind.conflict,
      422 => FailureKind.validation,
      429 => FailureKind.rateLimited,
      _ => FailureKind.server,
    };
    final retry = error.extensions['retry_after'];
    return Failure(
      code,
      code: error.status,
      kind: kind,
      fields: {
        for (final e in error.invalidParams.entries)
          e.key: e.value.isEmpty ? '' : e.value.first,
      },
      retryAfter: retry is num ? Duration(seconds: retry.toInt()) : null,
    );
  }
  return const Failure('SERVER_ERROR');
}

/// Runs [call] and rethrows any error as a [Failure].
Future<T> guardFailure<T>(Future<T> Function() call) async {
  try {
    return await call();
  } catch (e) {
    throw mapToFailure(e);
  }
}
