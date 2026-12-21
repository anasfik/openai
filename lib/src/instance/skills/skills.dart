import 'package:dart_openai/src/core/builder/base_api_url.dart';
import 'package:dart_openai/src/core/config/client_config.dart';
import 'package:dart_openai/src/core/constants/strings.dart';
import 'package:dart_openai/src/core/io/openai_file.dart';
import 'package:dart_openai/src/core/models/skills/models.dart';
import 'package:dart_openai/src/core/networking/client.dart';

/// The Skills API (`/skills`).
class OpenAISkills {
  final OpenAIClientConfig? _config;

  OpenAISkills([this._config]);

  String get _endpoint => OpenAIStrings.endpoints.skills;

  /// Lists skills.
  Future<OpenAISkillList> list(
      {String? after, int? limit, String? order}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: _endpoint,
        query: {
          if (after != null) 'after': after,
          if (limit != null) 'limit': limit.toString(),
          if (order != null) 'order': order,
        },
        config: _config,
      ),
      onSuccess: OpenAISkillList.fromMap,
      config: _config,
    );
  }

  Future<T> _upload<T>(
    String to,
    List<OpenAIFile> files,
    Map<String, String> fields,
    T Function(Map<String, dynamic>) onSuccess, {
    bool directory = false,
  }) {
    if (files.isEmpty) {
      throw ArgumentError.value(
          files, 'files', 'At least one file is required.');
    }
    final field = (directory || files.length > 1) ? 'files[]' : 'files';
    return OpenAINetworkingClient.fileUpload<T>(
      to: to,
      body: fields,
      file: files.first,
      fileField: field,
      extraFiles:
          files.skip(1).map((f) => multipartFromOpenAIFile(field, f)).toList(),
      onSuccess: onSuccess,
      config: _config,
    );
  }

  /// Creates a skill from [files]: a single zip archive sent as the `files`
  /// field, or a directory upload (`files[]` parts) when [directory] is true
  /// or more than one file is given. A one-file directory still needs
  /// [directory]: true — the API treats a lone `files` part as a zip.
  Future<OpenAISkillModel> create({
    required List<OpenAIFile> files,
    bool directory = false,
  }) async {
    return _upload(
      BaseApiUrlBuilder.buildFor(_config, _endpoint),
      files,
      const {},
      OpenAISkillModel.fromMap,
      directory: directory,
    );
  }

  /// Sets the default version of a skill.
  Future<OpenAISkillModel> updateDefaultVersion({
    required String skillId,
    required String defaultVersion,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint, skillId),
      body: {'default_version': defaultVersion},
      onSuccess: OpenAISkillModel.fromMap,
      config: _config,
    );
  }

  /// Creates a new immutable version of a skill.
  Future<OpenAISkillVersionModel> createVersion({
    required String skillId,
    required List<OpenAIFile> files,
    bool? isDefault,
    bool directory = false,
  }) async {
    return _upload(
      BaseApiUrlBuilder.buildFor(_config, '$_endpoint/$skillId/versions'),
      files,
      {if (isDefault != null) 'default': isDefault.toString()},
      OpenAISkillVersionModel.fromMap,
      directory: directory,
    );
  }

  /// Deletes a version of a skill. Returns the raw response map.
  Future<Map<String, dynamic>> deleteVersion({
    required String skillId,
    required String version,
  }) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(
        _config,
        '$_endpoint/$skillId/versions/$version',
      ),
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Retrieves a skill.
  Future<OpenAISkillModel> retrieve({required String skillId}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, skillId),
      onSuccess: OpenAISkillModel.fromMap,
      config: _config,
    );
  }

  /// Deletes a skill.
  Future<Map<String, dynamic>> delete({required String skillId}) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, skillId),
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Retrieves the content of a skill.
  Future<Map<String, dynamic>> getContent({required String skillId}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, '$_endpoint/$skillId/content'),
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Lists versions of a skill.
  Future<List<Map<String, dynamic>>> listVersions({
    required String skillId,
    String? after,
    int? limit,
    String? order,
  }) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: '$_endpoint/$skillId/versions',
        query: {
          if (after != null) 'after': after,
          if (limit != null) 'limit': limit.toString(),
          if (order != null) 'order': order,
        },
        config: _config,
      ),
      onSuccess: (response) => (response['data'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList(),
      config: _config,
    );
  }

  /// Retrieves a specific version of a skill.
  Future<Map<String, dynamic>> getVersion({
    required String skillId,
    required String version,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(
        _config,
        '$_endpoint/$skillId/versions/$version',
      ),
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Retrieves the content of a specific skill version
  /// (`GET /skills/{id}/versions/{version}/content`). Raw response map.
  Future<Map<String, dynamic>> getVersionContent({
    required String skillId,
    required String version,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(
        _config,
        '$_endpoint/$skillId/versions/$version/content',
      ),
      onSuccess: (response) => response,
      config: _config,
    );
  }
}
