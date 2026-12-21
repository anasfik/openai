// Wave 7+8: project users/groups/api_keys + external keys/storage/health +
// workload identity providers/federation rules. Mock-transport only.
import 'package:dart_openai/src/core/config/client_config.dart';
import 'package:dart_openai/src/core/networking/client.dart';
import 'package:dart_openai/src/instance/organization/organization.dart';
import 'package:test/test.dart';

import 'helpers/mock_client.dart';

OpenAIOrganization org() =>
    OpenAIOrganization(const OpenAIClientConfig(apiKey: 'sk-t'));

void main() {
  group('project users', () {
    test('createUser POSTs role/user_id/email, returns raw map', () async {
      final m = MockClient();
      m.expectJson(body: {'object': 'project_user', 'id': 'user_1'});
      OpenAINetworkingClient.clientFactory = () => m;
      final r = await org()
          .projects
          .createUser(projectId: 'proj_1', role: 'member', userId: 'user_1');
      expect(r['id'], 'user_1');
      expect(m.requests.single.method, 'POST');
      expect(
          m.requests.single.url.path, '/v1/organization/projects/proj_1/users');
      expect(decodedJsonBody(m.requests.single),
          {'user_id': 'user_1', 'role': 'member'});
    });

    test('list/retrieve/modify/delete user paths', () async {
      final m = MockClient();
      m.expectJson(body: {
        'data': [
          {'id': 'user_1'}
        ]
      });
      m.expectJson(body: {'id': 'user_1', 'role': 'member'});
      m.expectJson(body: {'id': 'user_1', 'role': 'owner'});
      m.expectJson(body: {'id': 'user_1', 'deleted': true});
      OpenAINetworkingClient.clientFactory = () => m;
      final p = org().projects;
      final list = await p.listUsers(projectId: 'proj_1', limit: 5);
      expect(list.single['id'], 'user_1');
      expect(m.requests[0].url.queryParameters['limit'], '5');
      await p.retrieveUser(projectId: 'proj_1', userId: 'user_1');
      expect(m.requests[1].url.path,
          '/v1/organization/projects/proj_1/users/user_1');
      await p.modifyUser(projectId: 'proj_1', userId: 'user_1', role: 'owner');
      expect(m.requests[2].method, 'POST');
      expect(decodedJsonBody(m.requests[2]), {'role': 'owner'});
      expect(await p.deleteUser(projectId: 'proj_1', userId: 'user_1'), true);
      expect(m.requests[3].method, 'DELETE');
    });
  });

  group('project groups', () {
    test('list/add/retrieve/remove paths', () async {
      final m = MockClient();
      m.expectJson(body: {
        'data': [
          {'id': 'grp_1'}
        ]
      });
      m.expectJson(body: {'id': 'grp_1', 'object': 'project_group'});
      m.expectJson(body: {'id': 'grp_1'});
      m.expectJson(body: {'deleted': true});
      OpenAINetworkingClient.clientFactory = () => m;
      final p = org().projects;
      await p.listGroups(projectId: 'proj_1', order: 'asc');
      expect(m.requests[0].url.queryParameters['order'], 'asc');
      await p.addGroup(projectId: 'proj_1', groupId: 'grp_1', role: 'member');
      expect(m.requests[1].method, 'POST');
      expect(decodedJsonBody(m.requests[1]),
          {'group_id': 'grp_1', 'role': 'member'});
      await p.retrieveGroup(
          projectId: 'proj_1', groupId: 'grp_1', groupType: 'custom');
      expect(m.requests[2].url.path,
          '/v1/organization/projects/proj_1/groups/grp_1');
      expect(m.requests[2].url.queryParameters['group_type'], 'custom');
      expect(await p.removeGroup(projectId: 'proj_1', groupId: 'grp_1'), true);
      expect(m.requests[3].method, 'DELETE');
    });
  });

  group('project api_keys', () {
    test('list/retrieve/update/delete paths', () async {
      final m = MockClient();
      m.expectJson(body: {
        'data': [
          {'id': 'key_1'}
        ]
      });
      m.expectJson(body: {'id': 'key_1'});
      m.expectJson(body: {
        'id': 'key_1',
        'scopes': ['api.model.read']
      });
      m.expectJson(body: {'deleted': true});
      OpenAINetworkingClient.clientFactory = () => m;
      final p = org().projects;
      await p.listApiKeys(
          projectId: 'proj_1', ownerProjectAccess: 'active', status: 'active');
      expect(
          m.requests[0].url.queryParameters['owner_project_access'], 'active');
      expect(m.requests[0].url.queryParameters['status'], 'active');
      await p.retrieveApiKey(
          projectId: 'proj_1', apiKeyId: 'key_1', includeDisabled: true);
      expect(m.requests[1].url.path,
          '/v1/organization/projects/proj_1/api_keys/key_1');
      expect(m.requests[1].url.queryParameters['include_disabled'], 'true');
      await p.updateApiKey(
          projectId: 'proj_1',
          apiKeyId: 'key_1',
          scopes: ['api.model.read'],
          expiresInSeconds: 3600);
      expect(m.requests[2].method, 'POST');
      expect(decodedJsonBody(m.requests[2]), {
        'expires_in_seconds': 3600,
        'scopes': ['api.model.read']
      });
      expect(
          await p.deleteApiKey(projectId: 'proj_1', apiKeyId: 'key_1'), true);
      expect(m.requests[3].method, 'DELETE');
    });
  });

  group('external keys', () {
    test('list/create/retrieve/delete/validate paths', () async {
      final m = MockClient();
      m.expectJson(body: {
        'data': [
          {'id': 'ek_1'}
        ]
      });
      m.expectJson(body: {'id': 'ek_1'});
      m.expectJson(body: {'id': 'ek_1'});
      m.expectJson(body: {'deleted': true});
      m.expectJson(body: {'id': 'ek_1', 'valid': true});
      OpenAINetworkingClient.clientFactory = () => m;
      final ek = org().externalKeys;
      await ek.list(purpose: 'storage', limit: 3);
      expect(m.requests[0].url.path, '/v1/organization/external_keys');
      expect(m.requests[0].url.queryParameters['purpose'], 'storage');
      await ek.create(body: {'purpose': 'storage', 'api_key': 'k'});
      expect(m.requests[1].method, 'POST');
      expect(decodedJsonBody(m.requests[1])['api_key'], 'k');
      await ek.retrieve(externalKeyId: 'ek_1');
      expect(m.requests[2].url.path, '/v1/organization/external_keys/ek_1');
      expect(await ek.delete(externalKeyId: 'ek_1'), true);
      await ek.validate(externalKeyId: 'ek_1');
      expect(m.requests[4].method, 'POST');
      expect(m.requests[4].url.path,
          '/v1/organization/external_keys/ek_1/validate');
    });
  });

  group('external storage', () {
    test('list/create/retrieve/delete/validate paths', () async {
      final m = MockClient();
      m.expectJson(body: {
        'data': [
          {'id': 'es_1'}
        ]
      });
      m.expectJson(body: {'id': 'es_1'});
      m.expectJson(body: {'id': 'es_1'});
      m.expectJson(body: {'deleted': true});
      m.expectJson(body: {'id': 'es_1', 'valid': true});
      OpenAINetworkingClient.clientFactory = () => m;
      final es = org().externalStorage;
      await es.list(projectId: 'proj_1');
      expect(m.requests[0].url.path, '/v1/organization/external_storage');
      expect(m.requests[0].url.queryParameters['project_id'], 'proj_1');
      await es.create(projectId: 'proj_1', provider: {'type': 'aws_s3'});
      expect(decodedJsonBody(m.requests[1]), {
        'project_id': 'proj_1',
        'provider': {'type': 'aws_s3'}
      });
      await es.retrieve(externalStorageId: 'es_1');
      expect(await es.delete(externalStorageId: 'es_1'), true);
      await es.validate(externalStorageId: 'es_1');
      expect(m.requests[4].url.path,
          '/v1/organization/external_storage/es_1/validate');
    });
  });

  group('health', () {
    test('org alert rules CRUD + alert get', () async {
      final m = MockClient();
      m.expectJson(body: {
        'data': [
          {'id': 'rule_1'}
        ]
      });
      m.expectJson(body: {'id': 'rule_1'});
      m.expectJson(body: {'id': 'rule_1'});
      m.expectJson(body: {'id': 'rule_1', 'name': 'New'});
      m.expectJson(body: {'deleted': true});
      m.expectJson(body: {'id': 'alert_1'});
      OpenAINetworkingClient.clientFactory = () => m;
      final h = org().health;
      await h.listAlertRules(type: 'spend', enabled: true, page: 2);
      expect(m.requests[0].url.path, '/v1/organization/health/alert_rules');
      expect(m.requests[0].url.queryParameters['type'], 'spend');
      expect(m.requests[0].url.queryParameters['enabled'], 'true');
      expect(m.requests[0].url.queryParameters['page'], '2');
      await h.createAlertRule(body: {'name': 'R', 'condition': {}});
      expect(m.requests[1].method, 'POST');
      await h.retrieveAlertRule(alertRuleId: 'rule_1');
      await h.updateAlertRule(
          alertRuleId: 'rule_1', body: {'expected_version': 1, 'name': 'New'});
      expect(m.requests[3].method, 'POST');
      expect(decodedJsonBody(m.requests[3])['expected_version'], 1);
      expect(await h.deleteAlertRule(alertRuleId: 'rule_1', expectedVersion: 2),
          true);
      expect(m.requests[4].method, 'DELETE');
      expect(m.requests[4].url.queryParameters['expected_version'], '2');
      await h.getAlert(alertId: 'alert_1');
      expect(m.requests[5].url.path, '/v1/organization/health/alerts/alert_1');
    });

    test('project alert rules CRUD + alert get', () async {
      final m = MockClient();
      m.expectJson(body: {
        'data': [
          {'id': 'rule_1'}
        ]
      });
      m.expectJson(body: {'id': 'alert_1'});
      OpenAINetworkingClient.clientFactory = () => m;
      final h = org().health;
      await h.listAlertRules(projectId: 'proj_1');
      expect(m.requests[0].url.path,
          '/v1/organization/projects/proj_1/health/alert_rules');
      await h.getAlert(alertId: 'alert_1', projectId: 'proj_1');
      expect(m.requests[1].url.path,
          '/v1/organization/projects/proj_1/health/alerts/alert_1');
    });
  });

  group('workload identity providers', () {
    test('provider CRUD + federation rules CRUD', () async {
      final m = MockClient();
      m.expectJson(body: {
        'data': [
          {'id': 'wip_1'}
        ]
      });
      m.expectJson(body: {'id': 'wip_1'});
      m.expectJson(body: {'id': 'wip_1'});
      m.expectJson(body: {'id': 'wip_1', 'name': 'New'});
      m.expectJson(body: {'deleted': true});
      m.expectJson(body: {
        'data': [
          {'id': 'fr_1'}
        ]
      });
      m.expectJson(body: {'id': 'fr_1'});
      m.expectJson(body: {'id': 'fr_1'});
      m.expectJson(body: {'id': 'fr_1', 'name': 'New'});
      m.expectJson(body: {'deleted': true});
      OpenAINetworkingClient.clientFactory = () => m;
      final w = org().workloadIdentityProviders;
      await w.list(limit: 3);
      expect(m.requests[0].url.path,
          '/v1/organization/workload_identity_providers');
      await w.create(body: {'name': 'P', 'type': 'oidc'});
      expect(m.requests[1].method, 'POST');
      await w.retrieve(providerId: 'wip_1');
      await w.update(providerId: 'wip_1', body: {'name': 'New'});
      expect(m.requests[3].method, 'POST');
      expect(await w.delete(providerId: 'wip_1'), true);
      await w.listFederationRules(
          providerId: 'wip_1', serviceAccountId: 'sa_1');
      expect(m.requests[5].url.path,
          '/v1/organization/workload_identity_providers/wip_1/federation_rules');
      expect(m.requests[5].url.queryParameters['service_account_id'], 'sa_1');
      await w.createFederationRule(
          providerId: 'wip_1', body: {'project_id': 'proj_1'});
      expect(m.requests[6].method, 'POST');
      await w.retrieveFederationRule(providerId: 'wip_1', ruleId: 'fr_1');
      await w.updateFederationRule(
          providerId: 'wip_1', ruleId: 'fr_1', body: {'name': 'New'});
      expect(await w.deleteFederationRule(providerId: 'wip_1', ruleId: 'fr_1'),
          true);
      expect(m.requests[9].url.path,
          '/v1/organization/workload_identity_providers/wip_1/federation_rules/fr_1');
    });
  });
}
