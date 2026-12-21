import 'dart:convert';

import 'package:dart_openai/dart_openai.dart';
import 'package:dart_openai/src/core/networking/client.dart';
import 'package:dart_openai/src/instance/chatkit/chatkit.dart';
import 'package:dart_openai/src/instance/decisions/decisions.dart';
import 'package:dart_openai/src/instance/live/live.dart';
import 'package:dart_openai/src/instance/organization/webhook_endpoints.dart';
import 'package:dart_openai/src/instance/safety/safety.dart';
import 'package:dart_openai/src/instance/vaults/vaults.dart';
import 'package:dart_openai/src/instance/webhook_endpoints/webhook_endpoints.dart';
import 'package:test/test.dart';

import 'helpers/mock_client.dart';

void main() {
  const config = OpenAIClientConfig(apiKey: 'sk-test');
  MockClient mock() {
    final m = MockClient();
    OpenAINetworkingClient.clientFactory = () => m;
    return m;
  }

  group('decisions', () {
    test('create POSTs /v1/decisions with body passthrough', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'dec_1'},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(), 'https://api.openai.com/v1/decisions');
            final b = decodedJsonBody(r);
            expect(b['model'], 'gpt-6-luna');
            expect(b['input'], 'hi');
            expect(b['questions'], isA<List>());
            return null;
          });
      final res = await OpenAIDecisions(config).create({
        'model': 'gpt-6-luna',
        'input': 'hi',
        'questions': ['q1'],
      });
      expect(res['id'], 'dec_1');
    });
  });

  group('safety', () {
    test('getAlert GETs /v1/safety/alerts/{id}', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'sa_1'},
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(r.url.toString(),
                'https://api.openai.com/v1/safety/alerts/sa_1');
            return null;
          });
      await OpenAISafety(config).getAlert(id: 'sa_1');
    });

    test('getCase GETs /v1/safety/cases/{id}', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'sc_1'},
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(r.url.toString(),
                'https://api.openai.com/v1/safety/cases/sc_1');
            return null;
          });
      await OpenAISafety(config).getCase(id: 'sc_1');
    });
  });

  group('chatkit', () {
    test('createSession POSTs /v1/chatkit/sessions', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'sess_1'},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(
                r.url.toString(), 'https://api.openai.com/v1/chatkit/sessions');
            expect(r.headers['OpenAI-Beta'], 'chatkit_beta=v1');
            expect(decodedJsonBody(r)['workflow'], isNotNull);
            return null;
          });
      await OpenAIChatKit(config).createSession({
        'workflow': {'id': 'wf_1'},
        'user': 'u1'
      });
    });

    test('cancelSession POSTs .../cancel', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'sess_1'},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/chatkit/sessions/sess_1/cancel');
            return null;
          });
      await OpenAIChatKit(config).cancelSession(sessionId: 'sess_1');
    });

    test('listThreads GETs with user+limit query', () async {
      final m = mock();
      m.expectJson(
          body: {
            'data': [
              {'id': 'thr_1'}
            ]
          },
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(r.url.path, '/v1/chatkit/threads');
            expect(r.url.queryParameters['user'], 'u1');
            expect(r.url.queryParameters['limit'], '5');
            return null;
          });
      final res = await OpenAIChatKit(config).listThreads(user: 'u1', limit: 5);
      expect(res, hasLength(1));
    });

    test('getThread GETs /v1/chatkit/threads/{id}', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'thr_1'},
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(r.url.toString(),
                'https://api.openai.com/v1/chatkit/threads/thr_1');
            return null;
          });
      await OpenAIChatKit(config).getThread(threadId: 'thr_1');
    });

    test('deleteThread DELETEs /v1/chatkit/threads/{id}', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'thr_1', 'deleted': true},
          assertRequest: (r) {
            expect(r.method, 'DELETE');
            expect(r.url.toString(),
                'https://api.openai.com/v1/chatkit/threads/thr_1');
            return null;
          });
      await OpenAIChatKit(config).deleteThread(threadId: 'thr_1');
    });

    test('listThreadItems GETs .../items with query', () async {
      final m = mock();
      m.expectJson(
          body: {'data': []},
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(r.url.path, '/v1/chatkit/threads/thr_1/items');
            expect(r.url.queryParameters['after'], 'item_9');
            return null;
          });
      await OpenAIChatKit(config)
          .listThreadItems(threadId: 'thr_1', after: 'item_9');
    });
  });

  group('live', () {
    test('createSession POSTs /v1/live/sessions', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'live_1'},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(), 'https://api.openai.com/v1/live/sessions');
            expect(decodedJsonBody(r)['session'], isNotNull);
            return null;
          });
      await OpenAILive(config).createSession({
        'session': {'model': 'gpt-4o-realtime'},
        'transport': {'type': 'webrtc'},
      });
    });

    test('acceptSession POSTs .../accept with body', () async {
      final m = mock();
      m.expectJson(
          body: {},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/live/sessions/live_1/accept');
            expect(decodedJsonBody(r)['session'], isNotNull);
            return null;
          });
      await OpenAILive(config).acceptSession(sessionId: 'live_1', body: {
        'session': {'voice': 'alloy'}
      });
    });

    test('forkSession POSTs .../fork', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'live_2'},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/live/sessions/live_1/fork');
            return null;
          });
      await OpenAILive(config).forkSession(sessionId: 'live_1', body: {
        'transport': {'type': 'sip'}
      });
    });

    test('hangupSession POSTs .../hangup and tolerates empty 200', () async {
      final m = mock();
      m.expectRaw(
          body: '',
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/live/sessions/live_1/hangup');
            return null;
          });
      await OpenAILive(config).hangupSession(sessionId: 'live_1');
    });

    test('referSession POSTs .../refer with target_uri', () async {
      final m = mock();
      m.expectJson(
          body: {},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/live/sessions/live_1/refer');
            expect(decodedJsonBody(r)['target_uri'], 'sip:+15551234');
            return null;
          });
      await OpenAILive(config).referSession(
          sessionId: 'live_1', body: {'target_uri': 'sip:+15551234'});
    });

    test('rejectSession POSTs .../reject with status_code', () async {
      final m = mock();
      m.expectJson(
          body: {},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/live/sessions/live_1/reject');
            expect(decodedJsonBody(r)['status_code'], 486);
            return null;
          });
      await OpenAILive(config)
          .rejectSession(sessionId: 'live_1', body: {'status_code': 486});
    });

    test('downloadContent GETs .../content raw', () async {
      final m = mock();
      m.expectRaw(
          body: 'RIFF-wav-bytes',
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(r.url.toString(),
                'https://api.openai.com/v1/live/sessions/live_1/content');
            return null;
          });
      final res = await OpenAILive(config).downloadContent(sessionId: 'live_1');
      expect(res, 'RIFF-wav-bytes');
    });
  });

  group('vaults', () {
    test('listVaults GETs /v1/vaults with query', () async {
      final m = mock();
      m.expectJson(
          body: {
            'data': [
              {'id': 'vault_1'}
            ]
          },
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(r.url.path, '/v1/vaults');
            expect(r.url.queryParameters['status'], 'active');
            expect(r.url.queryParameters['metadata[env]'], 'prod');
            return null;
          });
      final res = await OpenAIVaults(config)
          .listVaults(status: 'active', metadata: {'env': 'prod'});
      expect(res, hasLength(1));
    });

    test('createVault POSTs /v1/vaults', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'vault_1'},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(), 'https://api.openai.com/v1/vaults');
            expect(decodedJsonBody(r)['name'], 'prod');
            return null;
          });
      await OpenAIVaults(config).createVault({'name': 'prod'});
    });

    test('retrieveVault GETs /v1/vaults/{id}', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'vault_1'},
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(
                r.url.toString(), 'https://api.openai.com/v1/vaults/vault_1');
            return null;
          });
      await OpenAIVaults(config).retrieveVault(vaultId: 'vault_1');
    });

    test('updateVault POSTs /v1/vaults/{id}', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'vault_1'},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(
                r.url.toString(), 'https://api.openai.com/v1/vaults/vault_1');
            expect(decodedJsonBody(r)['name'], 'renamed');
            return null;
          });
      await OpenAIVaults(config)
          .updateVault(vaultId: 'vault_1', body: {'name': 'renamed'});
    });

    test('deleteVault DELETEs /v1/vaults/{id}', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'vault_1', 'deleted': true},
          assertRequest: (r) {
            expect(r.method, 'DELETE');
            expect(
                r.url.toString(), 'https://api.openai.com/v1/vaults/vault_1');
            return null;
          });
      await OpenAIVaults(config).deleteVault(vaultId: 'vault_1');
    });

    test('listCredentials GETs .../credentials with query', () async {
      final m = mock();
      m.expectJson(
          body: {'data': []},
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(r.url.path, '/v1/vaults/vault_1/credentials');
            expect(r.url.queryParameters['limit'], '3');
            return null;
          });
      await OpenAIVaults(config).listCredentials(vaultId: 'vault_1', limit: 3);
    });

    test('createCredential POSTs .../credentials', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'cred_1'},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/vaults/vault_1/credentials');
            expect(decodedJsonBody(r)['name'], 'api-key');
            expect(decodedJsonBody(r)['auth'], isNotNull);
            return null;
          });
      await OpenAIVaults(config).createCredential(vaultId: 'vault_1', body: {
        'name': 'api-key',
        'auth': {'type': 'bearer', 'secret': 'x'}
      });
    });

    test('retrieveCredential GETs nested path', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'cred_1'},
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(r.url.toString(),
                'https://api.openai.com/v1/vaults/vault_1/credentials/cred_1');
            return null;
          });
      await OpenAIVaults(config)
          .retrieveCredential(vaultId: 'vault_1', credentialId: 'cred_1');
    });

    test('rotateCredential POSTs nested path', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'cred_1'},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/vaults/vault_1/credentials/cred_1');
            expect(decodedJsonBody(r)['auth'], isNotNull);
            return null;
          });
      await OpenAIVaults(config)
          .rotateCredential(vaultId: 'vault_1', credentialId: 'cred_1', body: {
        'auth': {'type': 'bearer', 'secret': 'y'}
      });
    });

    test('deleteCredential DELETEs nested path', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'cred_1', 'deleted': true},
          assertRequest: (r) {
            expect(r.method, 'DELETE');
            expect(r.url.toString(),
                'https://api.openai.com/v1/vaults/vault_1/credentials/cred_1');
            return null;
          });
      await OpenAIVaults(config)
          .deleteCredential(vaultId: 'vault_1', credentialId: 'cred_1');
    });
  });

  group('webhook_endpoints', () {
    test('list GETs /v1/webhook_endpoints with query', () async {
      final m = mock();
      m.expectJson(
          body: {
            'data': [
              {'id': 'wh_1'}
            ]
          },
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(r.url.path, '/v1/webhook_endpoints');
            expect(r.url.queryParameters['limit'], '2');
            return null;
          });
      final res = await OpenAIWebhookEndpoints(config).list(limit: 2);
      expect(res, hasLength(1));
    });

    test('create POSTs /v1/webhook_endpoints', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'wh_1'},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/webhook_endpoints');
            expect(decodedJsonBody(r)['url'], 'https://example.com/hook');
            return null;
          });
      await OpenAIWebhookEndpoints(config).create({
        'name': 'prod',
        'url': 'https://example.com/hook',
        'event_types': ['response.completed'],
      });
    });

    test('retrieve GETs /v1/webhook_endpoints/{id}', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'wh_1'},
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(r.url.toString(),
                'https://api.openai.com/v1/webhook_endpoints/wh_1');
            return null;
          });
      await OpenAIWebhookEndpoints(config).retrieve(webhookEndpointId: 'wh_1');
    });

    test('update POSTs /v1/webhook_endpoints/{id}', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'wh_1'},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/webhook_endpoints/wh_1');
            expect(decodedJsonBody(r)['name'], 'renamed');
            return null;
          });
      await OpenAIWebhookEndpoints(config)
          .update(webhookEndpointId: 'wh_1', body: {'name': 'renamed'});
    });

    test('delete DELETEs /v1/webhook_endpoints/{id}', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'wh_1', 'deleted': true},
          assertRequest: (r) {
            expect(r.method, 'DELETE');
            expect(r.url.toString(),
                'https://api.openai.com/v1/webhook_endpoints/wh_1');
            return null;
          });
      await OpenAIWebhookEndpoints(config).delete(webhookEndpointId: 'wh_1');
    });

    test('rotateSecret POSTs .../rotate_secret', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'wh_1'},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/webhook_endpoints/wh_1/rotate_secret');
            return null;
          });
      await OpenAIWebhookEndpoints(config)
          .rotateSecret(webhookEndpointId: 'wh_1');
    });

    test('test POSTs .../test with event_type', () async {
      final m = mock();
      m.expectJson(
          body: {'success': true},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/webhook_endpoints/wh_1/test');
            expect(decodedJsonBody(r)['event_type'], 'response.completed');
            return null;
          });
      await OpenAIWebhookEndpoints(config).test(
          webhookEndpointId: 'wh_1',
          body: {'event_type': 'response.completed'});
    });

    test('listEventTypes GETs /v1/webhook_event_types', () async {
      final m = mock();
      m.expectJson(
          body: {
            'data': [
              {'type': 'response.completed'}
            ]
          },
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(r.url.toString(),
                'https://api.openai.com/v1/webhook_event_types');
            return null;
          });
      final res = await OpenAIWebhookEndpoints(config).listEventTypes();
      expect(res, hasLength(1));
    });
  });

  group('organization webhook_endpoints', () {
    test('list GETs /v1/organization/webhook_endpoints', () async {
      final m = mock();
      m.expectJson(
          body: {'data': []},
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(r.url.path, '/v1/organization/webhook_endpoints');
            expect(r.url.queryParameters['order'], 'desc');
            return null;
          });
      await OpenAIOrgWebhookEndpoints(config).list(order: 'desc');
    });

    test('create POSTs org path', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'wh_1'},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/organization/webhook_endpoints');
            expect(decodedJsonBody(r)['name'], 'org-hook');
            return null;
          });
      await OpenAIOrgWebhookEndpoints(config).create({
        'name': 'org-hook',
        'url': 'https://example.com/org',
        'event_types': ['batch.completed'],
      });
    });

    test('retrieve GETs org nested path', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'wh_1'},
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(r.url.toString(),
                'https://api.openai.com/v1/organization/webhook_endpoints/wh_1');
            return null;
          });
      await OpenAIOrgWebhookEndpoints(config)
          .retrieve(webhookEndpointId: 'wh_1');
    });

    test('update POSTs org nested path', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'wh_1'},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/organization/webhook_endpoints/wh_1');
            return null;
          });
      await OpenAIOrgWebhookEndpoints(config)
          .update(webhookEndpointId: 'wh_1', body: {'name': 'x'});
    });

    test('delete DELETEs org nested path', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'wh_1', 'deleted': true},
          assertRequest: (r) {
            expect(r.method, 'DELETE');
            expect(r.url.toString(),
                'https://api.openai.com/v1/organization/webhook_endpoints/wh_1');
            return null;
          });
      await OpenAIOrgWebhookEndpoints(config).delete(webhookEndpointId: 'wh_1');
    });

    test('rotateSecret POSTs org rotate_secret', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'wh_1'},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/organization/webhook_endpoints/wh_1/rotate_secret');
            return null;
          });
      await OpenAIOrgWebhookEndpoints(config)
          .rotateSecret(webhookEndpointId: 'wh_1');
    });

    test('test POSTs org test with event_type', () async {
      final m = mock();
      m.expectJson(
          body: {'success': true},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/organization/webhook_endpoints/wh_1/test');
            expect(decodedJsonBody(r)['event_type'], 'batch.completed');
            return null;
          });
      await OpenAIOrgWebhookEndpoints(config).test(
          webhookEndpointId: 'wh_1', body: {'event_type': 'batch.completed'});
    });

    test('listEventTypes GETs /v1/organization/webhook_event_types', () async {
      final m = mock();
      m.expectJson(
          body: {
            'data': ['batch.completed']
          },
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(r.url.toString(),
                'https://api.openai.com/v1/organization/webhook_event_types');
            return null;
          });
      final res = await OpenAIOrgWebhookEndpoints(config).listEventTypes();
      expect(res, hasLength(1));
    });
  });

  // Keep jsonEncode referenced for future multipart assertions.
  test('sanity', () {
    expect(jsonEncode({'a': 1}), '{"a":1}');
  });
}
