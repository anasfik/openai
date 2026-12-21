// Wave 6: organization profile/settings + users/roles/groups parity.
// Mock-transport only (no live API calls).
import 'package:dart_openai/src/core/config/client_config.dart';
import 'package:dart_openai/src/core/networking/client.dart';
import 'package:dart_openai/src/instance/organization/organization.dart';
import 'package:test/test.dart';

import 'helpers/mock_client.dart';

void main() {
  group('org profile + settings', () {
    test('getProfile GETs /organization', () async {
      final m = MockClient();
      m.expectJson(body: {'id': 'org_1', 'name': 'Acme'});
      OpenAINetworkingClient.clientFactory = () => m;
      final org = OpenAIOrganization(const OpenAIClientConfig(apiKey: 'sk-t'));
      final r = await org.getProfile();
      expect(r['id'], 'org_1');
      expect(m.requests.single.method, 'GET');
      expect(m.requests.single.url.path, '/v1/organization');
    });

    test('updateProfile POSTs title/description', () async {
      final m = MockClient();
      m.expectJson(body: {'id': 'org_1', 'title': 'New'});
      OpenAINetworkingClient.clientFactory = () => m;
      final org = OpenAIOrganization(const OpenAIClientConfig(apiKey: 'sk-t'));
      await org.updateProfile(title: 'New', description: 'Desc');
      expect(m.requests.single.method, 'POST');
      expect(decodedJsonBody(m.requests.single),
          {'title': 'New', 'description': 'Desc'});
    });

    test('apiKeyExpiryPolicy get org + project', () async {
      final m = MockClient();
      m.expectJson(body: {'object': 'organization.api_key_expiry_policy'});
      m.expectJson(body: {'object': 'organization.api_key_expiry_policy'});
      OpenAINetworkingClient.clientFactory = () => m;
      final org = OpenAIOrganization(const OpenAIClientConfig(apiKey: 'sk-t'));
      await org.apiKeyExpiryPolicy.get();
      await org.apiKeyExpiryPolicy.getForProject(projectId: 'proj_1');
      expect(m.requests[0].url.path, '/v1/organization/api_key_expiry_policy');
      expect(m.requests[1].url.path,
          '/v1/organization/projects/proj_1/api_key_expiry_policy');
    });

    test('apiKeySettings update POSTs creation', () async {
      final m = MockClient();
      m.expectJson(body: {'object': 'organization.api_key_settings'});
      OpenAINetworkingClient.clientFactory = () => m;
      final org = OpenAIOrganization(const OpenAIClientConfig(apiKey: 'sk-t'));
      await org.apiKeySettings.update(creation: {
        'user_owned_project_keys': {'allowed': true},
      });
      expect(m.requests.single.method, 'POST');
      expect(m.requests.single.url.path, '/v1/organization/api_key_settings');
      expect(decodedJsonBody(m.requests.single)['creation'], {
        'user_owned_project_keys': {'allowed': true},
      });
    });

    test('serviceTierSettings update POSTs enabled_tiers', () async {
      final m = MockClient();
      m.expectJson(body: {'object': 'organization.service_tier_settings'});
      m.expectJson(body: {'object': 'organization.service_tier_settings'});
      OpenAINetworkingClient.clientFactory = () => m;
      final org = OpenAIOrganization(const OpenAIClientConfig(apiKey: 'sk-t'));
      await org.serviceTierSettings.update(enabledTiers: 'all');
      await org.serviceTierSettings
          .updateForProject(projectId: 'proj_1', enabledTiers: ['flex']);
      expect(decodedJsonBody(m.requests[0]), {'enabled_tiers': 'all'});
      expect(m.requests[1].url.path,
          '/v1/organization/projects/proj_1/service_tier_settings');
      expect(decodedJsonBody(m.requests[1]), {
        'enabled_tiers': ['flex'],
      });
    });

    test('textWatermarking update POSTs enabled_model_ids', () async {
      final m = MockClient();
      m.expectJson(body: {'object': 'organization.text_watermarking'});
      OpenAINetworkingClient.clientFactory = () => m;
      final org = OpenAIOrganization(const OpenAIClientConfig(apiKey: 'sk-t'));
      await org.textWatermarking.update(enabledModelIds: ['gpt-5']);
      expect(m.requests.single.url.path, '/v1/organization/text_watermarking');
      expect(decodedJsonBody(m.requests.single), {
        'enabled_model_ids': ['gpt-5'],
      });
    });
  });

  group('users/roles/groups parity', () {
    test('users.modify POSTs role, returns OrgUser', () async {
      final m = MockClient();
      m.expectJson(body: {
        'object': 'organization.user',
        'id': 'user_1',
        'email': 'a@b.c',
        'role': 'owner',
        'added_at': 1700000000,
      });
      OpenAINetworkingClient.clientFactory = () => m;
      final org = OpenAIOrganization(const OpenAIClientConfig(apiKey: 'sk-t'));
      final u = await org.users.modify(userId: 'user_1', role: 'owner');
      expect(u.id, 'user_1');
      expect(m.requests.single.method, 'POST');
      expect(m.requests.single.url.path, '/v1/organization/users/user_1');
      expect(decodedJsonBody(m.requests.single), {'role': 'owner'});
    });

    test('users.delete DELETEs, returns bool', () async {
      final m = MockClient();
      m.expectJson(body: {
        'id': 'user_1',
        'object': 'organization.user',
        'deleted': true
      });
      OpenAINetworkingClient.clientFactory = () => m;
      final org = OpenAIOrganization(const OpenAIClientConfig(apiKey: 'sk-t'));
      expect(await org.users.delete(userId: 'user_1'), isTrue);
      expect(m.requests.single.method, 'DELETE');
    });

    test('user role assignments CRUD', () async {
      final m = MockClient();
      m.expectJson(body: {
        'object': 'list',
        'data': [
          {'object': 'organization.user_role_assignment'},
        ],
      });
      m.expectJson(body: {'object': 'organization.user_role_assignment'});
      m.expectJson(body: {'object': 'organization.user_role_assignment'});
      m.expectJson(body: {'deleted': true});
      OpenAINetworkingClient.clientFactory = () => m;
      final org = OpenAIOrganization(const OpenAIClientConfig(apiKey: 'sk-t'));
      final roles = await org.users.listRoles(userId: 'user_1');
      expect(roles, hasLength(1));
      await org.users.assignRole(userId: 'user_1', roleId: 'role_1');
      expect(decodedJsonBody(m.requests[1]), {'role_id': 'role_1'});
      await org.users.retrieveRole(userId: 'user_1', roleId: 'role_1');
      expect(
          m.requests[2].url.path, '/v1/organization/users/user_1/roles/role_1');
      expect(await org.users.unassignRole(userId: 'user_1', roleId: 'role_1'),
          isTrue);
      expect(m.requests[3].method, 'DELETE');
    });

    test('roles.create/update/delete', () async {
      final m = MockClient();
      m.expectJson(body: {
        'object': 'organization.role',
        'id': 'role_1',
        'name': 'auditor',
        'permissions': ['organization.read'],
      });
      m.expectJson(body: {
        'object': 'organization.role',
        'id': 'role_1',
        'name': 'auditor',
        'permissions': ['organization.read'],
      });
      m.expectJson(body: {'deleted': true});
      OpenAINetworkingClient.clientFactory = () => m;
      final org = OpenAIOrganization(const OpenAIClientConfig(apiKey: 'sk-t'));
      final r = await org.roles
          .create(roleName: 'auditor', permissions: ['organization.read']);
      expect(r.id, 'role_1');
      expect(decodedJsonBody(m.requests[0]), {
        'role_name': 'auditor',
        'permissions': ['organization.read'],
      });
      await org.roles.update(roleId: 'role_1', description: 'reads only');
      expect(decodedJsonBody(m.requests[1]), {'description': 'reads only'});
      expect(await org.roles.delete(roleId: 'role_1'), isTrue);
      expect(m.requests[2].method, 'DELETE');
      expect(m.requests[2].url.path, '/v1/organization/roles/role_1');
    });

    test('groups.retrieve + retrieveUser + role assignment CRUD', () async {
      final m = MockClient();
      m.expectJson(body: {
        'object': 'organization.group',
        'id': 'group_1',
        'name': 'eng',
      });
      m.expectJson(body: {'object': 'organization.group.user'});
      m.expectJson(body: {'object': 'organization.group_role_assignment'});
      m.expectJson(body: {'object': 'organization.group_role_assignment'});
      m.expectJson(body: {'deleted': true});
      OpenAINetworkingClient.clientFactory = () => m;
      final org = OpenAIOrganization(const OpenAIClientConfig(apiKey: 'sk-t'));
      final g = await org.groups.retrieve(groupId: 'group_1');
      expect(g.id, 'group_1');
      await org.groups.retrieveUser(groupId: 'group_1', userId: 'user_1');
      expect(m.requests[1].url.path,
          '/v1/organization/groups/group_1/users/user_1');
      await org.groups.assignRole(groupId: 'group_1', roleId: 'role_1');
      expect(decodedJsonBody(m.requests[2]), {'role_id': 'role_1'});
      await org.groups.retrieveRole(groupId: 'group_1', roleId: 'role_1');
      expect(m.requests[3].url.path,
          '/v1/organization/groups/group_1/roles/role_1');
      expect(
          await org.groups.unassignRole(groupId: 'group_1', roleId: 'role_1'),
          isTrue);
      expect(m.requests[4].method, 'DELETE');
    });
  });

  group('admin/invites/serviceAccounts/projects parity', () {
    test('adminApiKeys.get + invites.retrieve', () async {
      final m = MockClient();
      m.expectJson(body: {
        'object': 'organization.admin_api_key',
        'id': 'key_1',
        'name': 'ci',
      });
      m.expectJson(body: {
        'object': 'organization.invite',
        'id': 'inv_1',
        'email': 'a@b.c',
        'role': 'reader',
      });
      OpenAINetworkingClient.clientFactory = () => m;
      final org = OpenAIOrganization(const OpenAIClientConfig(apiKey: 'sk-t'));
      final k = await org.adminApiKeys.get(keyId: 'key_1');
      expect(k.id, 'key_1');
      final inv = await org.invites.retrieve(inviteId: 'inv_1');
      expect(inv.id, 'inv_1');
      expect(m.requests[1].url.path, '/v1/organization/invites/inv_1');
    });

    test('serviceAccounts.retrieve + update', () async {
      final m = MockClient();
      m.expectJson(body: {
        'object': 'organization.service_account',
        'id': 'sa_1',
        'name': 'bot',
        'role': 'reader',
      });
      m.expectJson(body: {
        'object': 'organization.service_account',
        'id': 'sa_1',
        'name': 'bot2',
        'role': 'owner',
      });
      OpenAINetworkingClient.clientFactory = () => m;
      final org = OpenAIOrganization(const OpenAIClientConfig(apiKey: 'sk-t'));
      final sa = await org.serviceAccounts
          .retrieve(projectId: 'proj_1', serviceAccountId: 'sa_1');
      expect(sa.id, 'sa_1');
      final up = await org.serviceAccounts.update(
          projectId: 'proj_1',
          serviceAccountId: 'sa_1',
          name: 'bot2',
          role: 'owner');
      expect(up.name, 'bot2');
      expect(m.requests[1].method, 'POST');
      expect(m.requests[1].url.path,
          '/v1/organization/projects/proj_1/service_accounts/sa_1');
      expect(decodedJsonBody(m.requests[1]), {'name': 'bot2', 'role': 'owner'});
    });

    test('projects.modify POSTs name/external_key_id/geography', () async {
      final m = MockClient();
      m.expectJson(body: {
        'object': 'organization.project',
        'id': 'proj_1',
        'name': 'Renamed',
      });
      OpenAINetworkingClient.clientFactory = () => m;
      final org = OpenAIOrganization(const OpenAIClientConfig(apiKey: 'sk-t'));
      final p = await org.projects.modify(projectId: 'proj_1', name: 'Renamed');
      expect(p.name, 'Renamed');
      expect(m.requests.single.method, 'POST');
      expect(m.requests.single.url.path, '/v1/organization/projects/proj_1');
      expect(decodedJsonBody(m.requests.single), {'name': 'Renamed'});
    });

    test('projects model/hosted permission writes', () async {
      final m = MockClient();
      m.expectJson(body: {'object': 'organization.project.model_permissions'});
      m.expectJson(body: {'deleted': true});
      m.expectJson(
          body: {'object': 'organization.project.hosted_tool_permissions'});
      OpenAINetworkingClient.clientFactory = () => m;
      final org = OpenAIOrganization(const OpenAIClientConfig(apiKey: 'sk-t'));
      await org.projects.updateModelPermissions(
          projectId: 'proj_1', mode: 'allow_list', modelIds: ['gpt-5']);
      expect(decodedJsonBody(m.requests[0]), {
        'mode': 'allow_list',
        'model_ids': ['gpt-5']
      });
      expect(m.requests[0].url.path,
          '/v1/organization/projects/proj_1/model_permissions');
      await org.projects.deleteModelPermissions(projectId: 'proj_1');
      expect(m.requests[1].method, 'DELETE');
      await org.projects
          .updateHostedToolPermissions(projectId: 'proj_1', body: {
        'web_search': {'enabled': true}
      });
      expect(decodedJsonBody(m.requests[2]), {
        'web_search': {'enabled': true},
      });
    });

    test('rateLimits.update POSTs fields', () async {
      final m = MockClient();
      m.expectJson(body: {'object': 'organization.project.rate_limit'});
      OpenAINetworkingClient.clientFactory = () => m;
      final org = OpenAIOrganization(const OpenAIClientConfig(apiKey: 'sk-t'));
      await org.rateLimits.update(
          projectId: 'proj_1',
          rateLimitId: 'rl_1',
          maxRequestsPer1Minute: 100,
          maxTokensPer1Minute: 1000);
      expect(m.requests.single.method, 'POST');
      expect(m.requests.single.url.path,
          '/v1/organization/projects/proj_1/rate_limits/rl_1');
      expect(decodedJsonBody(m.requests.single), {
        'max_requests_per_1_minute': 100,
        'max_tokens_per_1_minute': 1000,
      });
    });

    test('certificates.get/modify + project list/activate', () async {
      final m = MockClient();
      m.expectJson(body: {'object': 'certificate', 'id': 'cert_1'});
      m.expectJson(body: {'object': 'certificate', 'id': 'cert_1'});
      m.expectJson(body: {
        'object': 'list',
        'data': [
          {'object': 'certificate'},
        ],
      });
      m.expectJson(body: {'object': 'certificate'});
      OpenAINetworkingClient.clientFactory = () => m;
      final org = OpenAIOrganization(const OpenAIClientConfig(apiKey: 'sk-t'));
      await org.certificates.get(certificateId: 'cert_1');
      expect(m.requests[0].url.path, '/v1/organization/certificates/cert_1');
      await org.certificates.modify(certificateId: 'cert_1', name: 'CA2');
      expect(decodedJsonBody(m.requests[1]), {'name': 'CA2'});
      final list = await org.certificates.listForProject(projectId: 'proj_1');
      expect(list, hasLength(1));
      expect(m.requests[2].url.path,
          '/v1/organization/projects/proj_1/certificates');
      await org.certificates
          .activateForProject(projectId: 'proj_1', ids: ['cert_1']);
      expect(m.requests[3].url.path,
          '/v1/organization/projects/proj_1/certificates/activate');
      expect(decodedJsonBody(m.requests[3]), {
        'certificate_ids': ['cert_1'],
      });
    });
  });
}
