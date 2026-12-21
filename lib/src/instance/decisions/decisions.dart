import 'package:dart_openai/src/core/builder/base_api_url.dart';
import 'package:dart_openai/src/core/config/client_config.dart';
import 'package:dart_openai/src/core/constants/strings.dart';
import 'package:dart_openai/src/core/networking/client.dart';

/// The decisions API (`/decisions`).
class OpenAIDecisions {
  final OpenAIClientConfig? _config;

  OpenAIDecisions([this._config]);

  String get _endpoint => OpenAIStrings.endpoints.decisions;

  /// Creates a decision with a flexible body
  /// (`model`, `input`, `questions`, ... per the spec).
  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      body: body,
      onSuccess: (response) => response,
      config: _config,
    );
  }
}
