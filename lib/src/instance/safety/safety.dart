import 'package:dart_openai/src/core/builder/base_api_url.dart';
import 'package:dart_openai/src/core/config/client_config.dart';
import 'package:dart_openai/src/core/constants/strings.dart';
import 'package:dart_openai/src/core/networking/client.dart';

/// The safety API (`/safety/alerts`, `/safety/cases`).
class OpenAISafety {
  final OpenAIClientConfig? _config;

  OpenAISafety([this._config]);

  String get _endpoint => OpenAIStrings.endpoints.safety;

  /// Retrieves a project safety alert by id.
  Future<Map<String, dynamic>> getAlert({required String id}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, '$_endpoint/alerts', id),
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Retrieves a safety case by id.
  Future<Map<String, dynamic>> getCase({required String id}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, '$_endpoint/cases', id),
      onSuccess: (response) => response,
      config: _config,
    );
  }
}
