import 'dart:developer' as dev;

import 'package:http/http.dart';
import 'package:meta/meta.dart';

import '../constants/strings.dart';

@protected
@immutable
@internal
abstract final class OpenAILogger {
  /// The valid min length of an api key.
  static const int _kValidApiKeyLength = 10;

  /// {@template openai_logger_is_active}
  /// Whether to show operations flow logs at all.
  /// {@endtemplate}
  static bool isActive = true;

  /// {@template openai_logger_show_responses_logs}
  /// Whether to include response bodies in logs.
  /// {@endtemplate}
  static bool showResponsesLogs = false;

  /// Changes the logger active state.
  ///
  /// if true, the logger will log messages.
  /// Logs a message, if the logger is active.
  static void log(String message, [Object? error]) {
    if (isActive) {
      dev.log(message, name: OpenAIStrings.openai, error: error);
    }
  }

  /// Logs the response of a request, if the logger is active.
  static void logResponseBody(Object? response) {
    if (isActive && showResponsesLogs) {
      if (response is Response) {
        dev.log(response.body.toString(), name: OpenAIStrings.openai);
      } else {
        dev.log(
          response.toString(),
          name: OpenAIStrings.openai,
        );
      }
    }
  }

  /// Logs that a request to an [endpoint] is being made, if the logger is active.
  static void logEndpoint(String endpoint) {
    log('accessing endpoint: $endpoint');
  }

  /// Logs that an api key is being set, if the logger is active.
  static void logAPIKey([String? apiKey]) {
    if (apiKey != null && isValidApiKey(apiKey)) {
      final hiddenApiKey = apiKey.replaceRange(0, apiKey.length - 4, '****');
      log('api key set to $hiddenApiKey');
    } else {
      log('api key is set but not valid');
    }
  }

  /// Whether a header's value must never be written to the logs.
  static bool _isSensitiveHeader(String name) {
    final lower = name.toLowerCase();
    return lower.contains('authorization') ||
        lower.contains('key') ||
        lower.contains('token') ||
        lower.contains('secret') ||
        lower.contains('cookie');
  }

  /// Returns a copy of [headers] that is safe to log: sensitive header values
  /// (authorization, api keys, tokens, secrets, cookies) are masked.
  static Map<String, String> redactHeaders(Map<String, dynamic> headers) {
    return headers.map(
      (key, value) => MapEntry(
        key,
        _isSensitiveHeader(key) ? '****' : value.toString(),
      ),
    );
  }

  /// simple check for api key validity
  static bool isValidApiKey(String key) {
    return key.isNotEmpty &&
        key.startsWith('sk-') &&
        key.length > _kValidApiKeyLength;
  }

  /// Logs that an baseUrl key is being set, if the logger is active.
  static void logBaseUrl([String? baseUrl]) {
    if (baseUrl != null) {
      log('base url set to $baseUrl');
    } else {
      log('base url is set');
    }
  }

  static void logVersion([String? version]) {
    if (version != null) {
      log('API version set to $version');
    } else {
      log('API version is set');
    }
  }

  /// Logs that an organization id is being set, if the logger is active.
  static void logOrganization(String? organizationId) {
    log('organization id set to $organizationId');
  }

  static void logStartRequest(String from) {
    return log('starting request to $from');
  }

  static void requestToWithStatusCode(String url, int statusCode) {
    return log('request to $url finished with status code $statusCode');
  }

  static void startingDecoding() {
    return log('starting decoding response body');
  }

  static void decodedSuccessfully() {
    return log('response body decoded successfully');
  }

  static void errorOcurred([Object? error]) {
    return log('an error occurred, throwing exception: $error');
  }

  static void requestFinishedSuccessfully() {
    return log('request finished successfully');
  }

  static void streamResponseDone() {
    return log('stream response is done');
  }

  static void startReadStreamResponse() {
    return log('Starting to reading stream response');
  }

  static void logIncludedHeaders(
    Map<String, dynamic> additionalHeadersToRequests,
  ) {
    final redacted = redactHeaders(additionalHeadersToRequests);
    for (final entry in redacted.entries) {
      log('header ${entry.key}:${entry.value} will be added to all requets');
    }
  }

  static void startingTryCheckingForError() {
    return log('starting to check for error in the response.');
  }

  static void errorFoundInRequest() {
    return log('error found in request, throwing exception');
  }

  static void unexpectedResponseGotten() {
    return log(
      'unexpected response gotten, this means that a change is made to the api, please open an issue on github',
    );
  }

  static void noErrorFound() {
    return log('Good, no error found in response.');
  }

  static void creatingFile(String fileName) {
    return log('creating output file: $fileName');
  }

  static void fileCreatedSuccessfully(String fileName) {
    return log('file $fileName created successfully');
  }

  static void writingFileContent(String fileName) {
    return log('writing content to file $fileName');
  }

  static void fileContentWrittenSuccessfully(String fileName) {
    return log('content written to file $fileName successfully');
  }

  static void requestsTimeoutChanged(Duration requestsTimeOut) {
    return log('requests timeout changed to $requestsTimeOut');
  }

  static void logIsWeb(bool isWeb) {
    return log('isWeb set to $isWeb');
  }
}
