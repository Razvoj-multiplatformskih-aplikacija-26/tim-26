import 'dart:convert';
import 'dart:io';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:relic/relic.dart' hide Result;

final _problemMimeType = MimeType.parse(ProblemDto.mediaType);

Response json(int status, Object? body) => Response(
  status,
  body: Body.fromString(jsonEncode(body), mimeType: MimeType.json),
);

/// Domenska greska ide na mrezu istim kodom bez obzira ko je poslao poziv.
Response problem(DomainError error) => problemResponse(error.toProblem());

Response problemResponse(ProblemDto problem) => Response(
  problem.status,
  body: Body.fromString(
    jsonEncode(problem.toJson()),
    mimeType: _problemMimeType,
  ),
);

Response badRequest(String title) => problemResponse(
  ProblemDto(status: 400, code: ErrorCodes.badRequest, title: title),
);

Response respondList(Result<ShoppingList> result, {int status = 200}) =>
    switch (result) {
      Success(:final value) => json(status, value.toDto().toJson()),
      Failure(:final error) => problem(error),
    };

Response respondPrice(Result<PriceEntry> result, {int status = 200}) =>
    switch (result) {
      Success(:final value) => json(status, value.toDto().toJson()),
      Failure(:final error) => problem(error),
    };

const maxBodyBytes = 16 * 1024;

final class UnsupportedMediaType implements Exception {
  const UnsupportedMediaType();
}

Future<Map<String, Object?>> readObject(Request request) async {
  if (request.mimeType != MimeType.json) throw const UnsupportedMediaType();
  return switch (jsonDecode(
    await request.readAsString(maxLength: maxBodyBytes),
  )) {
    final Map<String, Object?> object => object,
    _ => throw const FormatException('Expected a JSON object'),
  };
}

Middleware handleErrors() =>
    (Handler next) => (Request request) async {
      try {
        return await next(request);
      } on FormatException catch (error) {
        return badRequest(error.message);
      } on UnsupportedMediaType {
        return problemResponse(unsupportedMediaType);
      } on MaxBodySizeExceeded {
        return problemResponse(payloadTooLarge);
      } catch (error, stackTrace) {
        stderr.writeln('${request.method} ${request.url.path}: $error\n$stackTrace');
        return problemResponse(serverError);
      }
    };

const unsupportedMediaType = ProblemDto(
  status: 415,
  code: ErrorCodes.unsupportedMediaType,
  title: 'Expected application/json',
);

const payloadTooLarge = ProblemDto(
  status: 413,
  code: ErrorCodes.payloadTooLarge,
  title: 'Request body too large',
);

const serverError = ProblemDto(
  status: 500,
  code: ErrorCodes.serverError,
  title: 'Server error',
);

const idempotencyKeyReused = ProblemDto(
  status: 422,
  code: ErrorCodes.idempotencyKeyReused,
  title: 'Idempotency-Key was used for another change',
);

const externalServiceUnavailable = ProblemDto(
  status: 503,
  code: ErrorCodes.externalServiceUnavailable,
  title: 'External service unavailable',
);
