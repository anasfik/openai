import 'package:dart_openai/src/core/builder/base_api_url.dart';
import 'package:dart_openai/src/core/config/client_config.dart';
import 'package:dart_openai/src/core/constants/strings.dart';
import 'package:dart_openai/src/core/networking/client.dart';

/// The Live sessions API (`/live/sessions`).
class OpenAILive {
  final OpenAIClientConfig? _config;

  OpenAILive([this._config]);

  String get _endpoint => '${OpenAIStrings.endpoints.live}/sessions';

  /// Creates a Live session with a flexible body
  /// (`session`, `transport`, ... per the spec).
  Future<Map<String, dynamic>> createSession(Map<String, dynamic> body) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      body: body,
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Accepts a Live session (empty 200 body per spec).
  Future<Map<String, dynamic>> acceptSession({
    required String sessionId,
    required Map<String, dynamic> body,
  }) async {
    return _postAction(sessionId, 'accept', body: body);
  }

  /// Forks a Live session.
  Future<Map<String, dynamic>> forkSession({
    required String sessionId,
    required Map<String, dynamic> body,
  }) async {
    return _postAction(sessionId, 'fork', body: body);
  }

  /// Hangs up a Live session (empty 200 body per spec).
  Future<Map<String, dynamic>> hangupSession(
      {required String sessionId}) async {
    return _postAction(sessionId, 'hangup');
  }

  /// Refers a Live session (empty 200 body per spec).
  Future<Map<String, dynamic>> referSession({
    required String sessionId,
    required Map<String, dynamic> body,
  }) async {
    return _postAction(sessionId, 'refer', body: body);
  }

  /// Rejects a Live session (empty 200 body per spec).
  Future<Map<String, dynamic>> rejectSession({
    required String sessionId,
    required Map<String, dynamic> body,
  }) async {
    return _postAction(sessionId, 'reject', body: body);
  }

  /// Downloads the session recording (`audio/wav`) as a raw string.
  ///
  /// Note: like other binary downloads in this package, bytes are decoded
  /// as a UTF-8 string; binary payloads may not round-trip byte-exactly.
  Future<String> downloadContent({required String sessionId}) async {
    return OpenAINetworkingClient.get<String>(
      from:
          BaseApiUrlBuilder.buildFor(_config, '$_endpoint/$sessionId/content'),
      returnRawResponse: true,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> _postAction(
    String sessionId,
    String action, {
    Map<String, dynamic> body = const {},
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, '$_endpoint/$sessionId/$action'),
      body: body,
      onSuccess: (response) => response,
      config: _config,
    );
  }
}
