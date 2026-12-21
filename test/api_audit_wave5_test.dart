import 'package:dart_openai/dart_openai.dart';
import 'package:dart_openai/src/core/networking/client.dart';
import 'package:dart_openai/src/instance/organization/organization.dart';
import 'package:test/test.dart';

import 'helpers/mock_client.dart';

void main() {
  const config = OpenAIClientConfig(apiKey: 'sk-test');
  MockClient mock() {
    final m = MockClient();
    OpenAINetworkingClient.clientFactory = () => m;
    return m;
  }

  final spendLimitBody = {
    'object': 'organization.spend_limit',
    'threshold_amount': 100000,
    'currency': 'USD',
    'interval': 'month',
    'enforcement': 'block',
    'notification_channel': {
      'type': 'email',
      'recipients': ['ops@example.com'],
    },
  };

  group('rate limits project-scoped', () {
    test('list GETs project rate_limits path', () async {
      final m = mock();
      m.expectJson(
          body: {'data': [], 'has_more': false},
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(
                r.url.toString(),
                'https://api.openai.com/v1/organization/projects/proj_1/'
                'rate_limits');
            return null;
          });
      final org = OpenAIOrganization(config);
      await org.rateLimits.list(projectId: 'proj_1');
    });
  });

  group('service account api keys', () {
    test('createApiKey POSTs nested path, returns raw map', () async {
      final m = mock();
      m.expectJson(
          body: {
            'id': 'key_1',
            'object': 'organization.service_account.api_key'
          },
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(
                r.url.toString(),
                'https://api.openai.com/v1/organization/projects/proj_7/'
                'service_accounts/sa_1/api_keys');
            return null;
          });
      final org = OpenAIOrganization(config);
      final res = await org.serviceAccounts.createApiKey(
        projectId: 'proj_7',
        serviceAccountId: 'sa_1',
      );
      expect(res['id'], 'key_1');
    });
  });

  group('spend limit spec shape', () {
    test('update sends threshold_amount/currency/interval', () async {
      final m = mock();
      m.expectJson(
          body: spendLimitBody,
          assertRequest: (r) {
            final b = decodedJsonBody(r);
            expect(b['threshold_amount'], 100000);
            expect(b['currency'], 'USD');
            expect(b['interval'], 'month');
            expect(b.containsKey('hard_limit_usd'), isFalse);
            return null;
          });
      final org = OpenAIOrganization(config);
      final limit = await org.spendLimits.update(thresholdAmount: 100000);
      expect(limit.thresholdAmount, 100000);
      expect(limit.enforcement, 'block');
    });

    test('deleteSpendLimit DELETEs org spend_limit', () async {
      final m = mock();
      m.expectJson(
          body: {'object': 'organization.spend_limit.deleted', 'deleted': true},
          assertRequest: (r) {
            expect(r.method, 'DELETE');
            expect(r.url.toString(),
                'https://api.openai.com/v1/organization/spend_limit');
            return null;
          });
      final org = OpenAIOrganization(config);
      expect(await org.spendLimits.deleteSpendLimit(), isTrue);
    });

    test('project spend limit get/update/delete paths', () async {
      final org = OpenAIOrganization(config);
      var m = mock();
      m.expectJson(
          body: spendLimitBody,
          assertRequest: (r) {
            expect(
                r.url.toString(),
                'https://api.openai.com/v1/organization/projects/proj_1/'
                'spend_limit');
            return null;
          });
      await org.spendLimits.getProjectSpendLimit(projectId: 'proj_1');

      m = mock();
      m.expectJson(
          body: spendLimitBody,
          assertRequest: (r) {
            final b = decodedJsonBody(r);
            expect(b['threshold_amount'], 5000);
            return null;
          });
      await org.spendLimits.updateProjectSpendLimit(
        projectId: 'proj_1',
        thresholdAmount: 5000,
      );

      m = mock();
      m.expectJson(
          body: {'deleted': true},
          assertRequest: (r) {
            expect(r.method, 'DELETE');
            return null;
          });
      expect(await org.spendLimits.deleteProjectSpendLimit(projectId: 'proj_1'),
          isTrue);
    });
  });

  group('project spend alerts', () {
    const base =
        'https://api.openai.com/v1/organization/projects/proj_1/spend_alerts';
    final alertBody = {
      'id': 'al_9',
      'threshold_amount': 2500,
      'currency': 'USD',
      'interval': 'month',
      'notification_channel': {
        'type': 'email',
        'recipients': ['a@example.com'],
      },
    };

    test('list/create/retrieve/update/delete project alerts', () async {
      final org = OpenAIOrganization(config);
      var m = mock();
      m.expectJson(
          body: {
            'data': [alertBody],
            'has_more': false
          },
          assertRequest: (r) {
            expect(r.url.toString(), base);
            return null;
          });
      final page = await org.spendLimits.listProjectAlerts(projectId: 'proj_1');
      expect(page.data.single.id, 'al_9');

      m = mock();
      m.expectJson(
          body: alertBody,
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(), base);
            final b = decodedJsonBody(r);
            expect(b['threshold_amount'], 2500);
            return null;
          });
      await org.spendLimits.createProjectAlert(
        projectId: 'proj_1',
        thresholdAmount: 2500,
        recipients: ['a@example.com'],
      );

      m = mock();
      m.expectJson(
          body: alertBody,
          assertRequest: (r) {
            expect(r.url.toString(), '$base/al_9');
            return null;
          });
      await org.spendLimits
          .retrieveProjectAlert(projectId: 'proj_1', alertId: 'al_9');

      m = mock();
      m.expectJson(
          body: alertBody,
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(), '$base/al_9');
            return null;
          });
      await org.spendLimits.updateProjectAlert(
        projectId: 'proj_1',
        alertId: 'al_9',
        thresholdAmount: 2500,
        recipients: ['a@example.com'],
      );

      m = mock();
      m.expectJson(
          body: {'deleted': true},
          assertRequest: (r) {
            expect(r.method, 'DELETE');
            return null;
          });
      expect(
          await org.spendLimits
              .deleteProjectAlert(projectId: 'proj_1', alertId: 'al_9'),
          isTrue);
    });
  });
}
