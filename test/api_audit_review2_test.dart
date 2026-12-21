// Second code-review fixes: spec-shape corrections for organization admin
// + images edit svg multipart flattening. Mock-transport only.
import 'package:dart_openai/src/core/config/client_config.dart';
import 'package:dart_openai/src/core/io/openai_file.dart';
import 'package:dart_openai/src/core/networking/client.dart';
import 'package:dart_openai/src/instance/images/images.dart';
import 'package:dart_openai/src/instance/organization/organization.dart';
import 'package:test/test.dart';

import 'helpers/mock_client.dart';

const config = OpenAIClientConfig(apiKey: 'sk-t');

OpenAIOrganization org() => OpenAIOrganization(config);

void main() {
  group('blocking 1: data retention retention_type', () {
    test('update sends retention_type, parses object/type', () async {
      final m = MockClient();
      m.expectJson(body: {
        'object': 'organization.data_retention',
        'type': 'zero_data_retention',
      });
      OpenAINetworkingClient.clientFactory = () => m;
      final c = await org().dataRetention.update(
            retentionType: 'zero_data_retention',
          );
      expect(decodedJsonBody(m.requests.single),
          {'retention_type': 'zero_data_retention'});
      expect(c.object, 'organization.data_retention');
      expect(c.type, 'zero_data_retention');
    });

    test('project update sends retention_type', () async {
      final m = MockClient();
      m.expectJson(body: {
        'object': 'project.data_retention',
        'type': 'organization_default',
      });
      OpenAINetworkingClient.clientFactory = () => m;
      final c = await org().dataRetention.updateForProject(
            projectId: 'proj_1',
            retentionType: 'organization_default',
          );
      expect(m.requests.single.url.path,
          '/v1/organization/projects/proj_1/data_retention');
      expect(decodedJsonBody(m.requests.single),
          {'retention_type': 'organization_default'});
      expect(c.type, 'organization_default');
    });
  });

  group('blocking 2: groups.addUser singular user_id', () {
    test('posts {user_id} only', () async {
      final m = MockClient();
      m.expectJson(body: {});
      OpenAINetworkingClient.clientFactory = () => m;
      final ok = await org().groups.addUser(
            groupId: 'grp_1',
            userId: 'user_1',
          );
      expect(ok, isTrue);
      expect(decodedJsonBody(m.requests.single), {'user_id': 'user_1'});
      expect(m.requests.single.url.path, '/v1/organization/groups/grp_1/users');
    });
  });

  group('blocking 3: serviceAccounts.create has no role', () {
    test('sends only spec fields', () async {
      final m = MockClient();
      m.expectJson(body: {
        'id': 'sa_1',
        'name': 'bot',
        'role': 'member',
        'api_key': {},
      });
      OpenAINetworkingClient.clientFactory = () => m;
      await org().serviceAccounts.create(
            projectId: 'proj_1',
            name: 'bot',
            expiresInSeconds: 3600,
            createServiceAccountOnly: true,
          );
      expect(decodedJsonBody(m.requests.single), {
        'name': 'bot',
        'create_service_account_only': true,
        'expires_in_seconds': 3600,
      });
    });
  });

  group('blocking 4: listApiKeys ownerProjectAccess string enum', () {
    test('sends active string, not true', () async {
      final m = MockClient();
      m.expectJson(body: {'data': []});
      OpenAINetworkingClient.clientFactory = () => m;
      await org().projects.listApiKeys(
            projectId: 'proj_1',
            ownerProjectAccess: 'active',
          );
      expect(m.requests.single.url.queryParameters['owner_project_access'],
          'active');
    });
  });

  group('blocking 5: groups create/update send only name', () {
    test('create sends only name', () async {
      final m = MockClient();
      m.expectJson(body: {'id': 'grp_1', 'name': 'eng'});
      OpenAINetworkingClient.clientFactory = () => m;
      await org().groups.create(name: 'eng');
      expect(decodedJsonBody(m.requests.single), {'name': 'eng'});
    });

    test('update requires name and sends only name', () async {
      final m = MockClient();
      m.expectJson(body: {'id': 'grp_1', 'name': 'eng2'});
      OpenAINetworkingClient.clientFactory = () => m;
      await org().groups.update(groupId: 'grp_1', name: 'eng2');
      expect(decodedJsonBody(m.requests.single), {'name': 'eng2'});
    });
  });

  group('blocking 6: certificates.create no purpose, name optional', () {
    test('sends certificate only when name omitted', () async {
      final m = MockClient();
      m.expectJson(body: {'id': 'cert_1'});
      OpenAINetworkingClient.clientFactory = () => m;
      await org().certificates.create(certificate: 'PEM');
      expect(decodedJsonBody(m.requests.single), {'certificate': 'PEM'});
    });

    test('sends name when provided, never purpose', () async {
      final m = MockClient();
      m.expectJson(body: {'id': 'cert_1'});
      OpenAINetworkingClient.clientFactory = () => m;
      await org().certificates.create(name: 'CA', certificate: 'PEM');
      expect(decodedJsonBody(m.requests.single),
          {'name': 'CA', 'certificate': 'PEM'});
    });
  });

  group('minor 1+2+3+4: repeated query params and page', () {
    test('users.list sends repeated emails param', () async {
      final m = MockClient();
      m.expectJson(body: {'data': [], 'has_more': false});
      OpenAINetworkingClient.clientFactory = () => m;
      await org().users.list(emails: ['a@x.com', 'b@x.com']);
      final qp = m.requests.single.url.queryParametersAll;
      expect(qp['emails'], ['a@x.com', 'b@x.com']);
      expect(qp.containsKey('email'), isFalse);
    });

    test('auditLogs.list sends repeated resource_ids[]/event_types[]',
        () async {
      final m = MockClient();
      m.expectJson(body: {'data': [], 'has_more': false});
      OpenAINetworkingClient.clientFactory = () => m;
      await org().auditLogs.list(
        resourceIds: ['res_1'],
        eventTypes: ['api_key.updated', 'project.created'],
      );
      final qp = m.requests.single.url.queryParametersAll;
      expect(qp['resource_ids[]'], ['res_1']);
      expect(qp['event_types[]'], ['api_key.updated', 'project.created']);
      expect(qp.containsKey('resource_name'), isFalse);
    });

    test('costs.list sends page and repeated group_by', () async {
      final m = MockClient();
      m.expectJson(body: {'data': [], 'has_more': false});
      OpenAINetworkingClient.clientFactory = () => m;
      await org().costs.list(
        startTime: 1700000000,
        page: 3,
        groupBy: ['line_item', 'project'],
      );
      final qp = m.requests.single.url.queryParametersAll;
      expect(qp['page'], ['3']);
      expect(qp['group_by'], ['line_item', 'project']);
      expect(qp.containsKey('after'), isFalse);
    });

    test('usage sends page and repeated project_ids/group_by', () async {
      final m = MockClient();
      m.expectJson(body: {'data': []});
      OpenAINetworkingClient.clientFactory = () => m;
      await org().usage.usage(
        kind: 'completions',
        startTime: 1700000000,
        page: 2,
        projectIds: ['proj_1', 'proj_2'],
        groupBy: ['model'],
      );
      final qp = m.requests.single.url.queryParametersAll;
      expect(qp['page'], ['2']);
      expect(qp['project_ids'], ['proj_1', 'proj_2']);
      expect(qp['group_by'], ['model']);
      expect(qp.containsKey('after'), isFalse);
    });
  });

  group('minor 5: adminApiKeys.create expires_in_seconds, no scope', () {
    test('sends expires_in_seconds', () async {
      final m = MockClient();
      m.expectJson(body: {
        'id': 'key_1',
        'name': 'ops',
        'value': 'sk-admin-1',
        'created_at': 30,
      });
      OpenAINetworkingClient.clientFactory = () => m;
      await org().adminApiKeys.create(name: 'ops', expiresInSeconds: 3600);
      expect(decodedJsonBody(m.requests.single),
          {'name': 'ops', 'expires_in_seconds': 3600});
    });
  });

  group('minor 6: images edit svg flattened to svg[key] fields', () {
    test('multipart contains svg[model], not JSON string', () async {
      final m = MockClient();
      m.expectJson(
          body: {
            'created': 1,
            'data': [],
          },
          assertRequest: (request) {
            final f = multipartFields(request);
            expect(f['svg[model]'], 'gpt-image-1');
            expect(f.containsKey('svg'), isFalse);
            return null;
          });
      OpenAINetworkingClient.clientFactory = () => m;
      const file = OpenAIFile(bytes: [1, 2, 3], fileName: 'image.png');
      await OpenAIImages(config).edit(
        image: file,
        prompt: 'cat',
        svg: {'model': 'gpt-image-1'},
      );
    });
  });
}
