import 'package:dart_openai/src/core/builder/base_api_url.dart';
import 'package:dart_openai/src/core/config/client_config.dart';
import 'package:dart_openai/src/core/models/organization/models.dart';
import 'package:dart_openai/src/core/networking/client.dart';

class OpenAIOrganization {
  OpenAIOrganization([OpenAIClientConfig? config])
      : _config = config,
        projects = OpenAIProjects(config),
        users = OpenAIOrgUsers(config),
        invites = OpenAIInvites(config),
        auditLogs = OpenAIAuditLogs(config),
        costs = OpenAICosts(config),
        rateLimits = OpenAIRateLimits(config),
        adminApiKeys = OpenAIAdminApiKeys(config),
        usage = OpenAIUsage(config),
        spendLimits = OpenAISpendLimits(config),
        certificates = OpenAICertificates(config),
        groups = OpenAIGroups(config),
        serviceAccounts = OpenAIServiceAccounts(config),
        dataRetention = OpenAIDataRetention(config),
        roles = OpenAIRoles(config),
        apiKeyExpiryPolicy = OpenAIApiKeyExpiryPolicy(config),
        apiKeySettings = OpenAIApiKeySettings(config),
        serviceTierSettings = OpenAIServiceTierSettings(config),
        textWatermarking = OpenAITextWatermarking(config),
        externalKeys = OpenAIExternalKeys(config),
        externalStorage = OpenAIExternalStorage(config),
        health = OpenAIHealth(config),
        workloadIdentityProviders = OpenAIWorkloadIdentityProviders(config);

  final OpenAIClientConfig? _config;

  /// Organization profile. Payload schema loose; raw map.
  Future<Map<String, dynamic>> getProfile() async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, 'organization'),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  /// Update organization profile (title/description).
  Future<Map<String, dynamic>> updateProfile({
    String? title,
    String? description,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, 'organization'),
      body: {
        if (title != null) 'title': title,
        if (description != null) 'description': description,
      },
      onSuccess: (map) => map,
      config: _config,
    );
  }

  final OpenAIProjects projects;

  final OpenAIOrgUsers users;

  final OpenAIInvites invites;

  final OpenAIAuditLogs auditLogs;

  final OpenAICosts costs;

  final OpenAIRateLimits rateLimits;

  final OpenAIAdminApiKeys adminApiKeys;

  final OpenAIUsage usage;

  final OpenAISpendLimits spendLimits;

  final OpenAICertificates certificates;

  final OpenAIGroups groups;

  final OpenAIServiceAccounts serviceAccounts;

  final OpenAIDataRetention dataRetention;

  final OpenAIRoles roles;

  final OpenAIApiKeyExpiryPolicy apiKeyExpiryPolicy;

  final OpenAIApiKeySettings apiKeySettings;

  final OpenAIServiceTierSettings serviceTierSettings;

  final OpenAITextWatermarking textWatermarking;

  final OpenAIExternalKeys externalKeys;

  final OpenAIExternalStorage externalStorage;

  final OpenAIHealth health;

  final OpenAIWorkloadIdentityProviders workloadIdentityProviders;
}

class OpenAIProjects {
  final OpenAIClientConfig? _config;

  OpenAIProjects(this._config);

  String get _endpoint => 'organization/projects';

  Future<OpenAIOrgPage<OrgProject>> list({String? after, int? limit}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: _endpoint,
        query: {
          if (after != null) 'after': after,
          if (limit != null) 'limit': limit.toString(),
        },
        config: _config,
      ),
      onSuccess: (map) => OpenAIOrgPage.fromMap(map, OrgProject.fromMap),
      config: _config,
    );
  }

  Future<OrgProject> create({required String name}) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      body: {'name': name},
      onSuccess: OrgProject.fromMap,
      config: _config,
    );
  }

  Future<OrgProject> retrieve({required String projectId}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, projectId),
      onSuccess: OrgProject.fromMap,
      config: _config,
    );
  }

  Future<OrgProject> archive({required String projectId}) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, '$_endpoint/$projectId/archive'),
      onSuccess: OrgProject.fromMap,
      config: _config,
    );
  }

  /// Model permissions for a project. Payload schema is loose; raw map.
  Future<Map<String, dynamic>> modelPermissions({
    required String projectId,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(
        _config,
        '$_endpoint/$projectId/model_permissions',
      ),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  /// Hosted tool permissions for a project. Payload schema is loose; raw map.
  Future<Map<String, dynamic>> hostedToolPermissions({
    required String projectId,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(
        _config,
        '$_endpoint/$projectId/hosted_tool_permissions',
      ),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  /// Modify a project (name, external_key_id, geography).
  Future<OrgProject> modify({
    required String projectId,
    String? name,
    String? externalKeyId,
    String? geography,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint, projectId),
      body: {
        if (name != null) 'name': name,
        if (externalKeyId != null) 'external_key_id': externalKeyId,
        if (geography != null) 'geography': geography,
      },
      onSuccess: OrgProject.fromMap,
      config: _config,
    );
  }

  /// Update project model permissions. [mode] is 'allow_list' or 'deny_list'.
  Future<Map<String, dynamic>> updateModelPermissions({
    required String projectId,
    required String mode,
    required List<String> modelIds,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
        _config,
        '$_endpoint/$projectId/model_permissions',
      ),
      body: {'mode': mode, 'model_ids': modelIds},
      onSuccess: (map) => map,
      config: _config,
    );
  }

  /// Delete project model permissions.
  Future<Map<String, dynamic>> deleteModelPermissions({
    required String projectId,
  }) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(
        _config,
        '$_endpoint/$projectId/model_permissions',
      ),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  /// Update project hosted tool permissions. Body keys per spec
  /// (file_search/web_search/image_generation/mcp/code_interpreter); raw map.
  Future<Map<String, dynamic>> updateHostedToolPermissions({
    required String projectId,
    required Map<String, dynamic> body,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
        _config,
        '$_endpoint/$projectId/hosted_tool_permissions',
      ),
      body: body,
      onSuccess: (map) => map,
      config: _config,
    );
  }

  // --- Project users (spec payloads loose; raw maps) ---

  Future<Map<String, dynamic>> createUser({
    required String projectId,
    required String role,
    String? userId,
    String? email,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, '$_endpoint/$projectId/users'),
      body: {
        if (userId != null) 'user_id': userId,
        if (email != null) 'email': email,
        'role': role,
      },
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<List<Map<String, dynamic>>> listUsers({
    required String projectId,
    String? after,
    int? limit,
  }) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: '$_endpoint/$projectId/users',
        query: {
          if (after != null) 'after': after,
          if (limit != null) 'limit': limit.toString(),
        },
        config: _config,
      ),
      onSuccess: (map) => (map['data'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList(),
      config: _config,
    );
  }

  Future<Map<String, dynamic>> retrieveUser({
    required String projectId,
    required String userId,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(
        _config,
        '$_endpoint/$projectId/users',
        userId,
      ),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> modifyUser({
    required String projectId,
    required String userId,
    String? role,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
        _config,
        '$_endpoint/$projectId/users',
        userId,
      ),
      body: {
        if (role != null) 'role': role,
      },
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<bool> deleteUser({
    required String projectId,
    required String userId,
  }) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(
        _config,
        '$_endpoint/$projectId/users',
        userId,
      ),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }

  // --- Project groups (raw maps) ---

  Future<List<Map<String, dynamic>>> listGroups({
    required String projectId,
    String? after,
    int? limit,
    String? order,
  }) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: '$_endpoint/$projectId/groups',
        query: {
          if (after != null) 'after': after,
          if (limit != null) 'limit': limit.toString(),
          if (order != null) 'order': order,
        },
        config: _config,
      ),
      onSuccess: (map) => (map['data'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList(),
      config: _config,
    );
  }

  Future<Map<String, dynamic>> addGroup({
    required String projectId,
    required String groupId,
    required String role,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, '$_endpoint/$projectId/groups'),
      body: {'group_id': groupId, 'role': role},
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> retrieveGroup({
    required String projectId,
    required String groupId,
    String? groupType,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: '$_endpoint/$projectId/groups/$groupId',
        query: {
          if (groupType != null) 'group_type': groupType,
        },
        config: _config,
      ),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<bool> removeGroup({
    required String projectId,
    required String groupId,
  }) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(
        _config,
        '$_endpoint/$projectId/groups',
        groupId,
      ),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }

  // --- Project API keys (raw maps) ---

  Future<List<Map<String, dynamic>>> listApiKeys({
    required String projectId,
    String? after,
    int? limit,
    String? ownerProjectAccess,
    String? status,
  }) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: '$_endpoint/$projectId/api_keys',
        query: {
          if (after != null) 'after': after,
          if (limit != null) 'limit': limit.toString(),
          if (ownerProjectAccess != null)
            'owner_project_access': ownerProjectAccess,
          if (status != null) 'status': status,
        },
        config: _config,
      ),
      onSuccess: (map) => (map['data'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList(),
      config: _config,
    );
  }

  Future<Map<String, dynamic>> retrieveApiKey({
    required String projectId,
    required String apiKeyId,
    bool? includeDisabled,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: '$_endpoint/$projectId/api_keys/$apiKeyId',
        query: {
          if (includeDisabled != null)
            'include_disabled': includeDisabled.toString(),
        },
        config: _config,
      ),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> updateApiKey({
    required String projectId,
    required String apiKeyId,
    dynamic spendLimit,
    int? expiresInSeconds,
    List<String>? scopes,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
        _config,
        '$_endpoint/$projectId/api_keys',
        apiKeyId,
      ),
      body: {
        if (spendLimit != null) 'spend_limit': spendLimit,
        if (expiresInSeconds != null) 'expires_in_seconds': expiresInSeconds,
        if (scopes != null) 'scopes': scopes,
      },
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<bool> deleteApiKey({
    required String projectId,
    required String apiKeyId,
  }) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(
        _config,
        '$_endpoint/$projectId/api_keys',
        apiKeyId,
      ),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }
}

class OpenAIOrgUsers {
  final OpenAIClientConfig? _config;

  OpenAIOrgUsers(this._config);

  String get _endpoint => 'organization/users';

  Future<OpenAIOrgPage<OrgUser>> list({
    String? after,
    List<String>? emails,
    int? limit,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildWithQueryAll(
        endpoint: _endpoint,
        query: {
          if (after != null) 'after': [after],
          if (emails != null && emails.isNotEmpty) 'emails': emails,
          if (limit != null) 'limit': [limit.toString()],
        },
        config: _config,
      ),
      onSuccess: (map) => OpenAIOrgPage.fromMap(map, OrgUser.fromMap),
      config: _config,
    );
  }

  Future<OrgUser> retrieve({required String userId}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, userId),
      onSuccess: OrgUser.fromMap,
      config: _config,
    );
  }

  /// Modify a user (role). POST per spec.
  Future<OrgUser> modify({
    required String userId,
    String? role,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint, userId),
      body: {
        if (role != null) 'role': role,
      },
      onSuccess: OrgUser.fromMap,
      config: _config,
    );
  }

  Future<bool> delete({required String userId}) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, userId),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }

  String _rolesEndpoint(String userId) => '$_endpoint/$userId/roles';

  /// Role assignments for a user. Raw maps (assignment payload loose).
  Future<List<Map<String, dynamic>>> listRoles({
    required String userId,
  }) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildFor(_config, _rolesEndpoint(userId)),
      onSuccess: (map) => (map['data'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList(),
      config: _config,
    );
  }

  Future<Map<String, dynamic>> assignRole({
    required String userId,
    required String roleId,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _rolesEndpoint(userId)),
      body: {'role_id': roleId},
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> retrieveRole({
    required String userId,
    required String roleId,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _rolesEndpoint(userId), roleId),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<bool> unassignRole({
    required String userId,
    required String roleId,
  }) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(_config, _rolesEndpoint(userId), roleId),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }
}

class OpenAIInvites {
  final OpenAIClientConfig? _config;

  OpenAIInvites(this._config);

  String get _endpoint => 'organization/invites';

  Future<OpenAIOrgPage<OrgInvite>> list({
    String? after,
    int? limit,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: _endpoint,
        query: {
          if (after != null) 'after': after,
          if (limit != null) 'limit': limit.toString(),
        },
        config: _config,
      ),
      onSuccess: (map) => OpenAIOrgPage.fromMap(map, OrgInvite.fromMap),
      config: _config,
    );
  }

  Future<OrgInvite> create({
    required String email,
    required String role,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      body: {'email': email, 'role': role},
      onSuccess: OrgInvite.fromMap,
      config: _config,
    );
  }

  Future<bool> delete({required String inviteId}) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, inviteId),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }

  Future<OrgInvite> retrieve({required String inviteId}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, inviteId),
      onSuccess: OrgInvite.fromMap,
      config: _config,
    );
  }
}

class OpenAIAuditLogs {
  final OpenAIClientConfig? _config;

  OpenAIAuditLogs(this._config);

  Future<OpenAIOrgPage<AuditLogEntry>> list({
    int? effectiveAtGt,
    int? effectiveAtLt,
    List<String>? resourceIds,
    List<String>? eventTypes,
    int? limit,
    String? after,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildWithQueryAll(
        endpoint: 'organization/audit_logs',
        query: {
          if (effectiveAtGt != null) 'effective_at[gt]': ['$effectiveAtGt'],
          if (effectiveAtLt != null) 'effective_at[lt]': ['$effectiveAtLt'],
          if (resourceIds != null && resourceIds.isNotEmpty)
            'resource_ids[]': resourceIds,
          if (eventTypes != null && eventTypes.isNotEmpty)
            'event_types[]': eventTypes,
          if (limit != null) 'limit': [limit.toString()],
          if (after != null) 'after': [after],
        },
        config: _config,
      ),
      onSuccess: (map) => OpenAIOrgPage.fromMap(map, AuditLogEntry.fromMap),
      config: _config,
    );
  }
}

class OpenAICosts {
  final OpenAIClientConfig? _config;

  OpenAICosts(this._config);

  Future<OpenAIOrgPage<CostBucket>> list({
    required int startTime,
    int? endTime,
    int? limit,
    int? page,
    List<String>? groupBy,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildWithQueryAll(
        endpoint: 'organization/costs',
        query: {
          'start_time': [startTime.toString()],
          if (endTime != null) 'end_time': [endTime.toString()],
          if (limit != null) 'limit': [limit.toString()],
          if (page != null) 'page': [page.toString()],
          if (groupBy != null && groupBy.isNotEmpty) 'group_by': groupBy,
        },
        config: _config,
      ),
      onSuccess: (map) => OpenAIOrgPage.fromMap(map, CostBucket.fromMap),
      config: _config,
    );
  }
}

class OpenAIRateLimits {
  final OpenAIClientConfig? _config;

  OpenAIRateLimits(this._config);

  Future<OpenAIOrgPage<RateLimit>> list({
    required String projectId,
    int? limit,
    String? after,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: 'organization/projects/$projectId/rate_limits',
        query: {
          if (limit != null) 'limit': limit.toString(),
          if (after != null) 'after': after,
        },
        config: _config,
      ),
      onSuccess: (map) => OpenAIOrgPage.fromMap(map, RateLimit.fromMap),
      config: _config,
    );
  }

  /// Update a project rate limit. All fields optional per spec; raw map
  /// return (ProjectRateLimit payload loose).
  Future<Map<String, dynamic>> update({
    required String projectId,
    required String rateLimitId,
    int? maxRequestsPer1Minute,
    int? maxTokensPer1Minute,
    int? maxImagesPer1Minute,
    int? maxAudioMegabytesPer1Minute,
    int? maxRequestsPer1Day,
    int? batch1DayMaxInputTokens,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
        _config,
        'organization/projects/$projectId/rate_limits',
        rateLimitId,
      ),
      body: {
        if (maxRequestsPer1Minute != null)
          'max_requests_per_1_minute': maxRequestsPer1Minute,
        if (maxTokensPer1Minute != null)
          'max_tokens_per_1_minute': maxTokensPer1Minute,
        if (maxImagesPer1Minute != null)
          'max_images_per_1_minute': maxImagesPer1Minute,
        if (maxAudioMegabytesPer1Minute != null)
          'max_audio_megabytes_per_1_minute': maxAudioMegabytesPer1Minute,
        if (maxRequestsPer1Day != null)
          'max_requests_per_1_day': maxRequestsPer1Day,
        if (batch1DayMaxInputTokens != null)
          'batch_1_day_max_input_tokens': batch1DayMaxInputTokens,
      },
      onSuccess: (map) => map,
      config: _config,
    );
  }
}

class OpenAIAdminApiKeys {
  final OpenAIClientConfig? _config;

  OpenAIAdminApiKeys(this._config);

  String get _endpoint => 'organization/admin_api_keys';

  Future<OpenAIOrgPage<AdminApiKey>> list({
    int? limit,
    String? after,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: _endpoint,
        query: {
          if (limit != null) 'limit': limit.toString(),
          if (after != null) 'after': after,
        },
        config: _config,
      ),
      onSuccess: (map) => OpenAIOrgPage.fromMap(map, AdminApiKey.fromMap),
      config: _config,
    );
  }

  Future<AdminApiKey> create({
    required String name,
    int? expiresInSeconds,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      body: {
        'name': name,
        if (expiresInSeconds != null) 'expires_in_seconds': expiresInSeconds,
      },
      onSuccess: AdminApiKey.fromMap,
      config: _config,
    );
  }

  Future<bool> delete({required String keyId}) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, keyId),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }

  Future<AdminApiKey> get({required String keyId}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, keyId),
      onSuccess: AdminApiKey.fromMap,
      config: _config,
    );
  }
}

class OpenAIUsage {
  final OpenAIClientConfig? _config;

  OpenAIUsage(this._config);

  /// Usage report buckets for one of: completions, embeddings, moderations,
  /// images, audio_speeches, audio_transcriptions, vector_stores,
  /// code_interpreter_sessions, file_search_calls, web_search_calls.
  Future<List<Map<String, dynamic>>> usage({
    required String kind,
    required int startTime,
    int? endTime,
    int? bucketWidth,
    List<String>? projectIds,
    List<String>? groupBy,
    int? page,
    int? limit,
  }) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildWithQueryAll(
        endpoint: 'organization/usage/$kind',
        query: {
          'start_time': [startTime.toString()],
          if (endTime != null) 'end_time': [endTime.toString()],
          if (bucketWidth != null) 'bucket_width': [bucketWidth.toString()],
          if (projectIds != null && projectIds.isNotEmpty)
            'project_ids': projectIds,
          if (groupBy != null && groupBy.isNotEmpty) 'group_by': groupBy,
          if (page != null) 'page': [page.toString()],
          if (limit != null) 'limit': [limit.toString()],
        },
        config: _config,
      ),
      onSuccess: (map) => (map['data'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList(),
      config: _config,
    );
  }
}

class OpenAISpendLimits {
  final OpenAIClientConfig? _config;

  OpenAISpendLimits(this._config);

  String get _endpoint => 'organization/spend_limit';

  Future<OrgSpendLimit> get() async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      onSuccess: OrgSpendLimit.fromMap,
      config: _config,
    );
  }

  static Map<String, dynamic> _spendLimitBody({
    required int thresholdAmount,
    String currency = 'USD',
    String interval = 'month',
    List<String>? recipients,
    String? subjectPrefix,
  }) =>
      {
        'threshold_amount': thresholdAmount,
        'currency': currency,
        'interval': interval,
        if (recipients != null)
          'notification_channel': {
            'type': 'email',
            'recipients': recipients,
            if (subjectPrefix != null) 'subject_prefix': subjectPrefix,
          },
      };

  Future<OrgSpendLimit> update({
    required int thresholdAmount,
    String currency = 'USD',
    String interval = 'month',
    List<String>? recipients,
    String? subjectPrefix,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      body: _spendLimitBody(
        thresholdAmount: thresholdAmount,
        currency: currency,
        interval: interval,
        recipients: recipients,
        subjectPrefix: subjectPrefix,
      ),
      onSuccess: OrgSpendLimit.fromMap,
      config: _config,
    );
  }

  Future<bool> deleteSpendLimit() async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }

  String _projectSpendLimitEndpoint(String projectId) =>
      'organization/projects/$projectId/spend_limit';

  Future<OrgSpendLimit> getProjectSpendLimit({
    required String projectId,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(
          _config, _projectSpendLimitEndpoint(projectId)),
      onSuccess: OrgSpendLimit.fromMap,
      config: _config,
    );
  }

  Future<OrgSpendLimit> updateProjectSpendLimit({
    required String projectId,
    required int thresholdAmount,
    String currency = 'USD',
    String interval = 'month',
    List<String>? recipients,
    String? subjectPrefix,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
          _config, _projectSpendLimitEndpoint(projectId)),
      body: _spendLimitBody(
        thresholdAmount: thresholdAmount,
        currency: currency,
        interval: interval,
        recipients: recipients,
        subjectPrefix: subjectPrefix,
      ),
      onSuccess: OrgSpendLimit.fromMap,
      config: _config,
    );
  }

  Future<bool> deleteProjectSpendLimit({required String projectId}) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(
          _config, _projectSpendLimitEndpoint(projectId)),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }

  /// Spend alerts (`/organization/spend_alerts`).

  static const String _alertsEndpoint = 'organization/spend_alerts';

  static Map<String, dynamic> _alertBody({
    required int thresholdAmount,
    String currency = 'USD',
    String interval = 'month',
    required List<String> recipients,
    String? subjectPrefix,
  }) =>
      {
        'threshold_amount': thresholdAmount,
        'currency': currency,
        'interval': interval,
        'notification_channel': {
          'type': 'email',
          'recipients': recipients,
          if (subjectPrefix != null) 'subject_prefix': subjectPrefix,
        },
      };

  Future<OpenAIOrgPage<OrgSpendAlert>> listAlerts({
    String? after,
    String? before,
    int? limit,
    String? order,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: _alertsEndpoint,
        query: {
          if (after != null) 'after': after,
          if (before != null) 'before': before,
          if (limit != null) 'limit': limit.toString(),
          if (order != null) 'order': order,
        },
        config: _config,
      ),
      onSuccess: (map) => OpenAIOrgPage.fromMap(map, OrgSpendAlert.fromMap),
      config: _config,
    );
  }

  Future<OrgSpendAlert> createAlert({
    required int thresholdAmount,
    String currency = 'USD',
    String interval = 'month',
    required List<String> recipients,
    String? subjectPrefix,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _alertsEndpoint),
      body: _alertBody(
        thresholdAmount: thresholdAmount,
        currency: currency,
        interval: interval,
        recipients: recipients,
        subjectPrefix: subjectPrefix,
      ),
      onSuccess: OrgSpendAlert.fromMap,
      config: _config,
    );
  }

  Future<OrgSpendAlert> retrieveAlert({required String alertId}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _alertsEndpoint, alertId),
      onSuccess: OrgSpendAlert.fromMap,
      config: _config,
    );
  }

  Future<OrgSpendAlert> updateAlert({
    required String alertId,
    required int thresholdAmount,
    String currency = 'USD',
    String interval = 'month',
    required List<String> recipients,
    String? subjectPrefix,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _alertsEndpoint, alertId),
      body: _alertBody(
        thresholdAmount: thresholdAmount,
        currency: currency,
        interval: interval,
        recipients: recipients,
        subjectPrefix: subjectPrefix,
      ),
      onSuccess: OrgSpendAlert.fromMap,
      config: _config,
    );
  }

  Future<bool> deleteAlert({required String alertId}) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(_config, _alertsEndpoint, alertId),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }

  String _projectAlertsEndpoint(String projectId) =>
      'organization/projects/$projectId/spend_alerts';

  Future<OpenAIOrgPage<OrgSpendAlert>> listProjectAlerts({
    required String projectId,
    String? after,
    String? before,
    int? limit,
    String? order,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: _projectAlertsEndpoint(projectId),
        query: {
          if (after != null) 'after': after,
          if (before != null) 'before': before,
          if (limit != null) 'limit': limit.toString(),
          if (order != null) 'order': order,
        },
        config: _config,
      ),
      onSuccess: (map) => OpenAIOrgPage.fromMap(map, OrgSpendAlert.fromMap),
      config: _config,
    );
  }

  Future<OrgSpendAlert> createProjectAlert({
    required String projectId,
    required int thresholdAmount,
    String currency = 'USD',
    String interval = 'month',
    required List<String> recipients,
    String? subjectPrefix,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
          _config, _projectAlertsEndpoint(projectId)),
      body: _alertBody(
        thresholdAmount: thresholdAmount,
        currency: currency,
        interval: interval,
        recipients: recipients,
        subjectPrefix: subjectPrefix,
      ),
      onSuccess: OrgSpendAlert.fromMap,
      config: _config,
    );
  }

  Future<OrgSpendAlert> retrieveProjectAlert({
    required String projectId,
    required String alertId,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(
          _config, _projectAlertsEndpoint(projectId), alertId),
      onSuccess: OrgSpendAlert.fromMap,
      config: _config,
    );
  }

  Future<OrgSpendAlert> updateProjectAlert({
    required String projectId,
    required String alertId,
    required int thresholdAmount,
    String currency = 'USD',
    String interval = 'month',
    required List<String> recipients,
    String? subjectPrefix,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
          _config, _projectAlertsEndpoint(projectId), alertId),
      body: _alertBody(
        thresholdAmount: thresholdAmount,
        currency: currency,
        interval: interval,
        recipients: recipients,
        subjectPrefix: subjectPrefix,
      ),
      onSuccess: OrgSpendAlert.fromMap,
      config: _config,
    );
  }

  Future<bool> deleteProjectAlert({
    required String projectId,
    required String alertId,
  }) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(
          _config, _projectAlertsEndpoint(projectId), alertId),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }
}

class OpenAICertificates {
  final OpenAIClientConfig? _config;

  OpenAICertificates(this._config);

  String get _endpoint => 'organization/certificates';

  /// Payload schema is loose; raw page of maps.
  Future<OpenAIOrgPage<Map<String, dynamic>>> list({
    String? after,
    int? limit,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: _endpoint,
        query: {
          if (after != null) 'after': after,
          if (limit != null) 'limit': limit.toString(),
        },
        config: _config,
      ),
      onSuccess: (map) => OpenAIOrgPage.fromMap(map, (m) => m),
      config: _config,
    );
  }

  Future<Map<String, dynamic>> create({
    String? name,
    required String certificate,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      body: {
        if (name != null) 'name': name,
        'certificate': certificate,
      },
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<bool> delete({required String certificateId}) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, certificateId),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> activate({required List<String> ids}) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, '$_endpoint/activate'),
      body: {'certificate_ids': ids},
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> deactivate({required List<String> ids}) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, '$_endpoint/deactivate'),
      body: {'certificate_ids': ids},
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> get({required String certificateId}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, certificateId),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  /// Modify a certificate (name) via POST per spec.
  Future<Map<String, dynamic>> modify({
    required String certificateId,
    String? name,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint, certificateId),
      body: {
        if (name != null) 'name': name,
      },
      onSuccess: (map) => map,
      config: _config,
    );
  }

  String _projectEndpoint(String projectId) =>
      'organization/projects/$projectId/certificates';

  Future<List<Map<String, dynamic>>> listForProject({
    required String projectId,
    String? after,
    int? limit,
  }) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: _projectEndpoint(projectId),
        query: {
          if (after != null) 'after': after,
          if (limit != null) 'limit': limit.toString(),
        },
        config: _config,
      ),
      onSuccess: (map) => (map['data'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList(),
      config: _config,
    );
  }

  Future<Map<String, dynamic>> activateForProject({
    required String projectId,
    required List<String> ids,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
          _config, '${_projectEndpoint(projectId)}/activate'),
      body: {'certificate_ids': ids},
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> deactivateForProject({
    required String projectId,
    required List<String> ids,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
          _config, '${_projectEndpoint(projectId)}/deactivate'),
      body: {'certificate_ids': ids},
      onSuccess: (map) => map,
      config: _config,
    );
  }
}

class OpenAIGroups {
  final OpenAIClientConfig? _config;

  OpenAIGroups(this._config);

  String get _endpoint => 'organization/groups';

  Future<OpenAIOrgPage<OrgGroup>> list({String? after, int? limit}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: _endpoint,
        query: {
          if (after != null) 'after': after,
          if (limit != null) 'limit': limit.toString(),
        },
        config: _config,
      ),
      onSuccess: (map) => OpenAIOrgPage.fromMap(map, OrgGroup.fromMap),
      config: _config,
    );
  }

  Future<OrgGroup> create({
    required String name,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      body: {
        'name': name,
      },
      onSuccess: OrgGroup.fromMap,
      config: _config,
    );
  }

  /// Update via POST (no PATCH in the networking layer).
  Future<OrgGroup> update({
    required String groupId,
    required String name,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint, groupId),
      body: {
        'name': name,
      },
      onSuccess: OrgGroup.fromMap,
      config: _config,
    );
  }

  Future<bool> delete({required String groupId}) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, groupId),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }

  Future<List<Map<String, dynamic>>> listUsers(
      {required String groupId}) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildFor(_config, '$_endpoint/$groupId/users'),
      onSuccess: (map) => (map['data'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList(),
      config: _config,
    );
  }

  Future<bool> addUser({
    required String groupId,
    required String userId,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, '$_endpoint/$groupId/users'),
      body: {'user_id': userId},
      onSuccess: (map) => true,
      config: _config,
    );
  }

  Future<bool> removeUser({
    required String groupId,
    required String userId,
  }) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(
          _config, '$_endpoint/$groupId/users', userId),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }

  Future<List<Map<String, dynamic>>> listRoles(
      {required String groupId}) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildFor(_config, '$_endpoint/$groupId/roles'),
      onSuccess: (map) => (map['data'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList(),
      config: _config,
    );
  }

  Future<OrgGroup> retrieve({required String groupId}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, groupId),
      onSuccess: OrgGroup.fromMap,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> retrieveUser({
    required String groupId,
    required String userId,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(
          _config, '$_endpoint/$groupId/users', userId),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> assignRole({
    required String groupId,
    required String roleId,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, '$_endpoint/$groupId/roles'),
      body: {'role_id': roleId},
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> retrieveRole({
    required String groupId,
    required String roleId,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(
          _config, '$_endpoint/$groupId/roles', roleId),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<bool> unassignRole({
    required String groupId,
    required String roleId,
  }) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(
          _config, '$_endpoint/$groupId/roles', roleId),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }
}

class OpenAIServiceAccounts {
  final OpenAIClientConfig? _config;

  OpenAIServiceAccounts(this._config);

  String _base(String projectId) =>
      'organization/projects/$projectId/service_accounts';

  Future<OpenAIOrgPage<OrgServiceAccount>> list({
    required String projectId,
    String? after,
    int? limit,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: _base(projectId),
        query: {
          if (after != null) 'after': after,
          if (limit != null) 'limit': limit.toString(),
        },
        config: _config,
      ),
      onSuccess: (map) => OpenAIOrgPage.fromMap(map, OrgServiceAccount.fromMap),
      config: _config,
    );
  }

  Future<OrgServiceAccount> create({
    required String projectId,
    required String name,
    dynamic spendLimit,
    bool? createServiceAccountOnly,
    int? expiresInSeconds,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _base(projectId)),
      body: {
        'name': name,
        if (spendLimit != null) 'spend_limit': spendLimit,
        if (createServiceAccountOnly != null)
          'create_service_account_only': createServiceAccountOnly,
        if (expiresInSeconds != null) 'expires_in_seconds': expiresInSeconds,
      },
      onSuccess: OrgServiceAccount.fromMap,
      config: _config,
    );
  }

  Future<bool> delete({
    required String projectId,
    required String serviceAccountId,
  }) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(
        _config,
        _base(projectId),
        serviceAccountId,
      ),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }

  /// Retrieves a service account by ID.
  Future<OrgServiceAccount> retrieve({
    required String projectId,
    required String serviceAccountId,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(
        _config,
        _base(projectId),
        serviceAccountId,
      ),
      onSuccess: OrgServiceAccount.fromMap,
      config: _config,
    );
  }

  /// Modifies a service account.
  Future<OrgServiceAccount> update({
    required String projectId,
    required String serviceAccountId,
    String? name,
    String? role,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
        _config,
        _base(projectId),
        serviceAccountId,
      ),
      body: {
        if (name != null) 'name': name,
        if (role != null) 'role': role,
      },
      onSuccess: OrgServiceAccount.fromMap,
      config: _config,
    );
  }

  /// Creates an API key for a service account. Spec response is a loose
  /// object (`ServiceAccountApiKeyBody`); raw map.
  Future<Map<String, dynamic>> createApiKey({
    required String projectId,
    required String serviceAccountId,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
        _config,
        '${_base(projectId)}/$serviceAccountId/api_keys',
      ),
      body: const {},
      onSuccess: (map) => map,
      config: _config,
    );
  }
}

class OpenAIDataRetention {
  final OpenAIClientConfig? _config;

  OpenAIDataRetention(this._config);

  String get _endpoint => 'organization/data_retention';

  Future<DataRetentionConfig> get() async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      onSuccess: DataRetentionConfig.fromMap,
      config: _config,
    );
  }

  Future<DataRetentionConfig> update({required String retentionType}) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      body: {'retention_type': retentionType},
      onSuccess: DataRetentionConfig.fromMap,
      config: _config,
    );
  }

  Future<DataRetentionConfig> getForProject({
    required String projectId,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(
        _config,
        'organization/projects/$projectId/data_retention',
      ),
      onSuccess: DataRetentionConfig.fromMap,
      config: _config,
    );
  }

  Future<DataRetentionConfig> updateForProject({
    required String projectId,
    required String retentionType,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
        _config,
        'organization/projects/$projectId/data_retention',
      ),
      body: {'retention_type': retentionType},
      onSuccess: DataRetentionConfig.fromMap,
      config: _config,
    );
  }
}

class OpenAIRoles {
  final OpenAIClientConfig? _config;

  OpenAIRoles(this._config);

  String get _endpoint => 'organization/roles';

  Future<OpenAIOrgPage<OrgRole>> list() async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      onSuccess: (map) => OpenAIOrgPage.fromMap(map, OrgRole.fromMap),
      config: _config,
    );
  }

  Future<OrgRole> retrieve({required String roleId}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, roleId),
      onSuccess: OrgRole.fromMap,
      config: _config,
    );
  }

  /// Creates a custom role.
  Future<OrgRole> create({
    required String roleName,
    required List<String> permissions,
    String? description,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      body: {
        'role_name': roleName,
        'permissions': permissions,
        if (description != null) 'description': description,
      },
      onSuccess: OrgRole.fromMap,
      config: _config,
    );
  }

  /// Updates a role.
  Future<OrgRole> update({
    required String roleId,
    List<String>? permissions,
    String? description,
    String? roleName,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint, roleId),
      body: {
        if (permissions != null) 'permissions': permissions,
        if (description != null) 'description': description,
        if (roleName != null) 'role_name': roleName,
      },
      onSuccess: OrgRole.fromMap,
      config: _config,
    );
  }

  /// Deletes a role.
  Future<bool> delete({required String roleId}) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, roleId),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }
}

/// Organization API key expiry policy.
class OpenAIApiKeyExpiryPolicy {
  final OpenAIClientConfig? _config;

  const OpenAIApiKeyExpiryPolicy(this._config);

  static const String _endpoint = 'organization/api_key_expiry_policy';

  Future<Map<String, dynamic>> get() {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> getForProject({required String projectId}) {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(
        _config,
        'organization/projects/$projectId/api_key_expiry_policy',
      ),
      onSuccess: (map) => map,
      config: _config,
    );
  }
}

/// Organization API key settings.
class OpenAIApiKeySettings {
  final OpenAIClientConfig? _config;

  const OpenAIApiKeySettings(this._config);

  static const String _endpoint = 'organization/api_key_settings';

  Future<Map<String, dynamic>> get() {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  /// [creation] is the spec `creation` object
  /// (`user_owned_project_keys`, `service_account_keys`).
  Future<Map<String, dynamic>> update({
    required Map<String, dynamic> creation,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      body: <String, dynamic>{'creation': creation},
      onSuccess: (map) => map,
      config: _config,
    );
  }
}

/// Organization service-tier settings.
class OpenAIServiceTierSettings {
  final OpenAIClientConfig? _config;

  const OpenAIServiceTierSettings(this._config);

  static const String _endpoint = 'organization/service_tier_settings';

  Future<Map<String, dynamic>> get() {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  /// [enabledTiers] is `'all'` or a list of tier names.
  Future<Map<String, dynamic>> update({required Object enabledTiers}) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      body: <String, dynamic>{'enabled_tiers': enabledTiers},
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> getForProject({required String projectId}) {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(
        _config,
        'organization/projects/$projectId/service_tier_settings',
      ),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> updateForProject({
    required String projectId,
    required Object enabledTiers,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
        _config,
        'organization/projects/$projectId/service_tier_settings',
      ),
      body: <String, dynamic>{'enabled_tiers': enabledTiers},
      onSuccess: (map) => map,
      config: _config,
    );
  }
}

/// Organization text watermarking settings.
class OpenAITextWatermarking {
  final OpenAIClientConfig? _config;

  const OpenAITextWatermarking(this._config);

  static const String _endpoint = 'organization/text_watermarking';

  Future<Map<String, dynamic>> get() {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> update({List<String>? enabledModelIds}) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      body: <String, dynamic>{
        if (enabledModelIds != null) 'enabled_model_ids': enabledModelIds,
      },
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> getForProject({required String projectId}) {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(
        _config,
        'organization/projects/$projectId/text_watermarking',
      ),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> updateForProject({
    required String projectId,
    List<String>? enabledModelIds,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
        _config,
        'organization/projects/$projectId/text_watermarking',
      ),
      body: <String, dynamic>{
        if (enabledModelIds != null) 'enabled_model_ids': enabledModelIds,
      },
      onSuccess: (map) => map,
      config: _config,
    );
  }
}

/// Organization external key configurations (payloads loose; raw maps).
class OpenAIExternalKeys {
  final OpenAIClientConfig? _config;

  const OpenAIExternalKeys(this._config);

  static const String _endpoint = 'organization/external_keys';

  Future<List<Map<String, dynamic>>> list({
    int? limit,
    String? order,
    String? after,
    String? purpose,
  }) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: _endpoint,
        query: {
          if (limit != null) 'limit': limit.toString(),
          if (order != null) 'order': order,
          if (after != null) 'after': after,
          if (purpose != null) 'purpose': purpose,
        },
        config: _config,
      ),
      onSuccess: (map) => (map['data'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList(),
      config: _config,
    );
  }

  Future<Map<String, dynamic>> create({
    required Map<String, dynamic> body,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      body: body,
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> retrieve({required String externalKeyId}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, externalKeyId),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<bool> delete({required String externalKeyId}) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, externalKeyId),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> validate({
    required String externalKeyId,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
        _config,
        '$_endpoint/$externalKeyId/validate',
      ),
      body: const {},
      onSuccess: (map) => map,
      config: _config,
    );
  }
}

/// Organization external storage configurations (payloads loose; raw maps).
class OpenAIExternalStorage {
  final OpenAIClientConfig? _config;

  const OpenAIExternalStorage(this._config);

  static const String _endpoint = 'organization/external_storage';

  Future<List<Map<String, dynamic>>> list({
    String? projectId,
    String? after,
    String? order,
    int? limit,
  }) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: _endpoint,
        query: {
          if (projectId != null) 'project_id': projectId,
          if (after != null) 'after': after,
          if (order != null) 'order': order,
          if (limit != null) 'limit': limit.toString(),
        },
        config: _config,
      ),
      onSuccess: (map) => (map['data'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList(),
      config: _config,
    );
  }

  /// [provider] is the spec provider object (AWS/Azure/GCP/OCI/custom).
  Future<Map<String, dynamic>> create({
    required String projectId,
    required Map<String, dynamic> provider,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      body: {'project_id': projectId, 'provider': provider},
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> retrieve({
    required String externalStorageId,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, externalStorageId),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<bool> delete({required String externalStorageId}) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, externalStorageId),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> validate({
    required String externalStorageId,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
        _config,
        '$_endpoint/$externalStorageId/validate',
      ),
      body: const {},
      onSuccess: (map) => map,
      config: _config,
    );
  }
}

/// Organization health alert rules/alerts, org- and project-scoped
/// (payloads loose; raw maps).
class OpenAIHealth {
  final OpenAIClientConfig? _config;

  const OpenAIHealth(this._config);

  String _rulesBase(String? projectId) => projectId == null
      ? 'organization/health/alert_rules'
      : 'organization/projects/$projectId/health/alert_rules';

  String _alertsBase(String? projectId) => projectId == null
      ? 'organization/health/alerts'
      : 'organization/projects/$projectId/health/alerts';

  Future<List<Map<String, dynamic>>> listAlertRules({
    String? projectId,
    String? type,
    bool? enabled,
    int? limit,
    int? page,
  }) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: _rulesBase(projectId),
        query: {
          if (type != null) 'type': type,
          if (enabled != null) 'enabled': enabled.toString(),
          if (limit != null) 'limit': limit.toString(),
          if (page != null) 'page': page.toString(),
        },
        config: _config,
      ),
      onSuccess: (map) => (map['data'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList(),
      config: _config,
    );
  }

  /// [body] per spec: name, condition, enabled?, filters?, notifications?.
  Future<Map<String, dynamic>> createAlertRule({
    String? projectId,
    required Map<String, dynamic> body,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _rulesBase(projectId)),
      body: body,
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> retrieveAlertRule({
    required String alertRuleId,
    String? projectId,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(
        _config,
        _rulesBase(projectId),
        alertRuleId,
      ),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  /// Spec update body carries required `expected_version` plus optionals.
  Future<Map<String, dynamic>> updateAlertRule({
    required String alertRuleId,
    String? projectId,
    required Map<String, dynamic> body,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
        _config,
        _rulesBase(projectId),
        alertRuleId,
      ),
      body: body,
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<bool> deleteAlertRule({
    required String alertRuleId,
    String? projectId,
    required int expectedVersion,
  }) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: '${_rulesBase(projectId)}/$alertRuleId',
        query: {'expected_version': expectedVersion.toString()},
        config: _config,
      ),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> getAlert({
    required String alertId,
    String? projectId,
  }) async {
    return OpenAINetworkingClient.get(
      from:
          BaseApiUrlBuilder.buildFor(_config, _alertsBase(projectId), alertId),
      onSuccess: (map) => map,
      config: _config,
    );
  }
}

/// Platform workload identity providers + federation rules
/// (payloads loose; raw maps).
class OpenAIWorkloadIdentityProviders {
  final OpenAIClientConfig? _config;

  const OpenAIWorkloadIdentityProviders(this._config);

  static const String _endpoint = 'organization/workload_identity_providers';

  Future<List<Map<String, dynamic>>> list({
    int? limit,
    String? order,
    String? after,
  }) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: _endpoint,
        query: {
          if (limit != null) 'limit': limit.toString(),
          if (order != null) 'order': order,
          if (after != null) 'after': after,
        },
        config: _config,
      ),
      onSuccess: (map) => (map['data'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList(),
      config: _config,
    );
  }

  /// [body] per spec: name, type, issuer, audience (+ optionals).
  Future<Map<String, dynamic>> create({
    required Map<String, dynamic> body,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      body: body,
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> retrieve({required String providerId}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, providerId),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> update({
    required String providerId,
    required Map<String, dynamic> body,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint, providerId),
      body: body,
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<bool> delete({required String providerId}) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, providerId),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }

  // --- Federation rules ---

  String _rulesBase(String providerId) =>
      '$_endpoint/$providerId/federation_rules';

  Future<List<Map<String, dynamic>>> listFederationRules({
    required String providerId,
    int? limit,
    String? order,
    String? after,
    String? serviceAccountId,
  }) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: _rulesBase(providerId),
        query: {
          if (limit != null) 'limit': limit.toString(),
          if (order != null) 'order': order,
          if (after != null) 'after': after,
          if (serviceAccountId != null) 'service_account_id': serviceAccountId,
        },
        config: _config,
      ),
      onSuccess: (map) => (map['data'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList(),
      config: _config,
    );
  }

  /// [body] per spec: project_id, service_account_id, attribute_matchers
  /// (+ optionals).
  Future<Map<String, dynamic>> createFederationRule({
    required String providerId,
    required Map<String, dynamic> body,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _rulesBase(providerId)),
      body: body,
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> retrieveFederationRule({
    required String providerId,
    required String ruleId,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _rulesBase(providerId), ruleId),
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<Map<String, dynamic>> updateFederationRule({
    required String providerId,
    required String ruleId,
    required Map<String, dynamic> body,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _rulesBase(providerId), ruleId),
      body: body,
      onSuccess: (map) => map,
      config: _config,
    );
  }

  Future<bool> deleteFederationRule({
    required String providerId,
    required String ruleId,
  }) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(_config, _rulesBase(providerId), ruleId),
      onSuccess: (map) => map['deleted'] as bool? ?? true,
      config: _config,
    );
  }
}
