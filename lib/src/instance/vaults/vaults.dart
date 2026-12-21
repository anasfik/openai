import 'package:dart_openai/src/core/builder/base_api_url.dart';
import 'package:dart_openai/src/core/config/client_config.dart';
import 'package:dart_openai/src/core/constants/strings.dart';
import 'package:dart_openai/src/core/networking/client.dart';

/// The vaults API (`/vaults`, `/vaults/{vault_id}/credentials`).
class OpenAIVaults {
  final OpenAIClientConfig? _config;

  OpenAIVaults([this._config]);

  String get _endpoint => OpenAIStrings.endpoints.vaults;

  /// Lists vaults.
  Future<List<Map<String, dynamic>>> listVaults({
    int? limit,
    String? order,
    String? after,
    String? status,
    Map<String, String>? metadata,
  }) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: _endpoint,
        query: _listQuery(
            limit: limit,
            order: order,
            after: after,
            status: status,
            metadata: metadata),
        config: _config,
      ),
      onSuccess: _extractData,
      config: _config,
    );
  }

  /// Creates a vault with a flexible body (`name`, `metadata`).
  Future<Map<String, dynamic>> createVault(Map<String, dynamic> body) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      body: body,
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Retrieves a vault.
  Future<Map<String, dynamic>> retrieveVault({required String vaultId}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, vaultId),
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Updates a vault with a flexible body (`name`, `metadata`).
  Future<Map<String, dynamic>> updateVault({
    required String vaultId,
    required Map<String, dynamic> body,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint, vaultId),
      body: body,
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Deletes a vault.
  Future<Map<String, dynamic>> deleteVault({required String vaultId}) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, vaultId),
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Lists credentials in a vault.
  Future<List<Map<String, dynamic>>> listCredentials({
    required String vaultId,
    int? limit,
    String? order,
    String? after,
    String? status,
    Map<String, String>? metadata,
  }) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: '$_endpoint/$vaultId/credentials',
        query: _listQuery(
            limit: limit,
            order: order,
            after: after,
            status: status,
            metadata: metadata),
        config: _config,
      ),
      onSuccess: _extractData,
      config: _config,
    );
  }

  /// Creates a credential in a vault with a flexible body
  /// (`name`, `auth`, `metadata`).
  Future<Map<String, dynamic>> createCredential({
    required String vaultId,
    required Map<String, dynamic> body,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
          _config, '$_endpoint/$vaultId/credentials'),
      body: body,
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Retrieves a credential in a vault.
  Future<Map<String, dynamic>> retrieveCredential({
    required String vaultId,
    required String credentialId,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(
          _config, '$_endpoint/$vaultId/credentials', credentialId),
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Rotates a credential in a vault with a flexible body (`auth`, `metadata`).
  Future<Map<String, dynamic>> rotateCredential({
    required String vaultId,
    required String credentialId,
    required Map<String, dynamic> body,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
          _config, '$_endpoint/$vaultId/credentials', credentialId),
      body: body,
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Deletes a credential in a vault.
  Future<Map<String, dynamic>> deleteCredential({
    required String vaultId,
    required String credentialId,
  }) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(
          _config, '$_endpoint/$vaultId/credentials', credentialId),
      onSuccess: (response) => response,
      config: _config,
    );
  }

  static Map<String, String> _listQuery({
    int? limit,
    String? order,
    String? after,
    String? status,
    Map<String, String>? metadata,
  }) {
    return {
      if (limit != null) 'limit': limit.toString(),
      if (order != null) 'order': order,
      if (after != null) 'after': after,
      if (status != null) 'status': status,
      if (metadata != null)
        for (final entry in metadata.entries)
          'metadata[${entry.key}]': entry.value,
    };
  }

  static List<Map<String, dynamic>> _extractData(
      Map<String, dynamic> response) {
    return (response['data'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
  }
}
