import 'package:dart_openai/dart_openai.dart';
import 'package:dart_openai/src/core/networking/client.dart';
import 'package:dart_openai/src/instance/audio/audio.dart';
import 'package:dart_openai/src/instance/chat/chat.dart';
import 'package:dart_openai/src/instance/embedding/embedding.dart';
import 'package:dart_openai/src/instance/fine_tuning/fine_tuning.dart';
import 'package:dart_openai/src/instance/organization/organization.dart';
import 'package:dart_openai/src/instance/responses/responses.dart';
import 'package:dart_openai/src/instance/skills/skills.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import 'helpers/mock_client.dart';

void main() {
  const config = OpenAIClientConfig(apiKey: 'sk-test');
  MockClient mock() {
    final m = MockClient();
    OpenAINetworkingClient.clientFactory = () => m;
    return m;
  }

  const f1 = OpenAIFile(bytes: [1, 2], fileName: 'SKILL.md');
  const f2 = OpenAIFile(bytes: [3], fileName: 'helper.md');

  group('skills write side', () {
    test('model parses spec fields', () async {
      final m = mock();
      m.expectJson(body: {
        'id': 'skill_1',
        'object': 'skill',
        'name': 'n',
        'description': 'desc',
        'created_at': 1750000000,
        'default_version': '2',
        'latest_version': '3',
      });
      final s = await OpenAISkills(config).retrieve(skillId: 'skill_1');
      expect(s.description, 'desc');
      expect(s.defaultVersion, '2');
      expect(s.latestVersion, '3');
    });

    test('create uploads single zip as files field', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'skill_2', 'name': 'x'},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(), 'https://api.openai.com/v1/skills');
            final req = r as http.MultipartRequest;
            expect(req.files.map((f) => f.field), ['files']);
            return null;
          });
      final s = await OpenAISkills(config).create(files: [f1]);
      expect(s.id, 'skill_2');
    });

    test('create uploads directory as files[] fields', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'skill_3'},
          assertRequest: (r) {
            final req = r as http.MultipartRequest;
            expect(req.files.map((f) => f.field), ['files[]', 'files[]']);
            return null;
          });
      await OpenAISkills(config).create(files: [f1, f2]);
    });

    test('updateDefaultVersion posts default_version', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'skill_4', 'default_version': '5'},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(
                r.url.toString(), 'https://api.openai.com/v1/skills/skill_4');
            expect(decodedJsonBody(r)['default_version'], '5');
            return null;
          });
      final s = await OpenAISkills(config)
          .updateDefaultVersion(skillId: 'skill_4', defaultVersion: '5');
      expect(s.defaultVersion, '5');
    });

    test('createVersion posts files and default field, parses version',
        () async {
      final m = mock();
      m.expectJson(
          body: {
            'object': 'skill.version',
            'id': 'sv_1',
            'skill_id': 'skill_4',
            'version': '6',
            'created_at': 1750000001,
            'name': 'v6',
            'description': 'd',
          },
          assertRequest: (r) {
            expect(r.url.toString(),
                'https://api.openai.com/v1/skills/skill_4/versions');
            final req = r as http.MultipartRequest;
            expect(req.fields['default'], 'true');
            expect(req.files.single.field, 'files');
            return null;
          });
      final v = await OpenAISkills(config)
          .createVersion(skillId: 'skill_4', files: [f1], isDefault: true);
      expect(v.version, '6');
      expect(v.skillId, 'skill_4');
    });

    test('deleteVersion hits DELETE version path', () async {
      final m = mock();
      m.expectJson(
          body: {'deleted': true, 'id': 'sv_1', 'version': '6'},
          assertRequest: (r) {
            expect(r.method, 'DELETE');
            expect(r.url.toString(),
                'https://api.openai.com/v1/skills/skill_4/versions/6');
            return null;
          });
      final res = await OpenAISkills(config)
          .deleteVersion(skillId: 'skill_4', version: '6');
      expect(res['deleted'], isTrue);
    });

    test('listVersions sends limit/order/after query', () async {
      final m = mock();
      m.expectJson(
          body: {'data': []},
          assertRequest: (r) {
            expect(r.url.queryParameters,
                {'limit': '10', 'order': 'desc', 'after': 'v9'});
            return null;
          });
      await OpenAISkills(config).listVersions(
          skillId: 'skill_4', limit: 10, order: 'desc', after: 'v9');
    });
  });

  group('audio voices', () {
    test('createVoiceFromPrompt posts JSON prompt body', () async {
      final m = mock();
      m.expectJson(
          body: {
            'object': 'audio.voice',
            'id': 'voice_1',
            'type': 'prompt',
            'name': 'Warm',
            'created_at': 1750000000,
          },
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(), 'https://api.openai.com/v1/audio/voices');
            final b = decodedJsonBody(r);
            expect(b['type'], 'prompt');
            expect(b['name'], 'Warm');
            expect(b['prompt'], 'a warm voice');
            return null;
          });
      final v = await OpenAIAudio(config)
          .createVoiceFromPrompt(name: 'Warm', prompt: 'a warm voice');
      expect(v.id, 'voice_1');
      expect(v.type, 'prompt');
    });

    test('createVoiceFromConsent uploads audio_sample + consent', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'voice_2', 'type': 'audio_sample'},
          assertRequest: (r) {
            final req = r as http.MultipartRequest;
            expect(req.files.single.field, 'audio_sample');
            expect(req.fields['name'], 'Mine');
            expect(req.fields['consent'], 'cons_1');
            return null;
          });
      final v = await OpenAIAudio(config).createVoiceFromConsent(
          name: 'Mine', audioSample: f1, consentId: 'cons_1');
      expect(v.id, 'voice_2');
    });

    test('deleteVoice hits DELETE /audio/voices/{id}', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'voice_1', 'deleted': true},
          assertRequest: (r) {
            expect(r.method, 'DELETE');
            expect(r.url.toString(),
                'https://api.openai.com/v1/audio/voices/voice_1');
            return null;
          });
      final res = await OpenAIAudio(config).deleteVoice(voiceId: 'voice_1');
      expect(res['deleted'], isTrue);
    });

    test('updateVoiceConsent posts {name}', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'cons_1', 'name': 'New'},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/audio/voice_consents/cons_1');
            expect(decodedJsonBody(r)['name'], 'New');
            return null;
          });
      final res = await OpenAIAudio(config)
          .updateVoiceConsent(consentId: 'cons_1', name: 'New');
      expect(res['name'], 'New');
    });

    test('createVoiceConsent uploads recording field with name+language',
        () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'cons_2'},
          assertRequest: (r) {
            final req = r as http.MultipartRequest;
            expect(req.files.single.field, 'recording');
            expect(req.fields['name'], 'Jane');
            expect(req.fields['language'], 'en-US');
            return null;
          });
      await OpenAIAudio(config)
          .createVoiceConsent(file: f1, name: 'Jane', language: 'en-US');
    });
  });

  group('fine_tuning checkpoint permissions', () {
    test('list/create/delete round trip', () async {
      final m = mock();
      m.expectJson(
          body: {
            'data': [
              {
                'id': 'cp_1',
                'object': 'checkpoint.permission',
                'created_at': 1712211699,
                'project_id': 'proj_1',
              }
            ],
            'has_more': false,
          },
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(r.url.toString(),
                contains('/fine_tuning/checkpoints/ftm_1/permissions'));
            expect(r.url.queryParameters['project_id'], 'proj_1');
            return null;
          });
      m.expectJson(
          body: {'data': [], 'has_more': false},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(decodedJsonBody(r)['project_ids'], ['proj_2']);
            return null;
          });
      m.expectJson(
          body: {'id': 'cp_1', 'deleted': true},
          assertRequest: (r) {
            expect(r.method, 'DELETE');
            expect(r.url.toString(),
                contains('/fine_tuning/checkpoints/ftm_1/permissions/cp_1'));
            return null;
          });
      final ft = OpenAIFineTuning(config);
      final list = await ft.listCheckpointPermissions(
          checkpoint: 'ftm_1', projectId: 'proj_1');
      expect(list.single.projectId, 'proj_1');
      await ft.createCheckpointPermission(
          checkpoint: 'ftm_1', projectIds: ['proj_2']);
      final del = await ft.deleteCheckpointPermission(
          checkpoint: 'ftm_1', permissionId: 'cp_1');
      expect(del['deleted'], isTrue);
    });
  });

  group('organization spend alerts (spec paths/body)', () {
    test('create/retrieve/update against /organization/spend_alerts', () async {
      final m = mock();
      const alertBody = {
        'id': 'al_1',
        'object': 'organization.spend_alert',
        'threshold_amount': 2500,
        'currency': 'USD',
        'interval': 'month',
        'notification_channel': {
          'type': 'email',
          'recipients': ['fin@example.com'],
        },
      };
      m.expectJson(
          body: alertBody,
          assertRequest: (r) {
            expect(r.url.toString(),
                'https://api.openai.com/v1/organization/spend_alerts');
            final b = decodedJsonBody(r);
            expect(b['threshold_amount'], 2500);
            expect(b['currency'], 'USD');
            expect(
                b['notification_channel']['recipients'], ['fin@example.com']);
            return null;
          });
      m.expectJson(
          body: alertBody,
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(r.url.toString(),
                'https://api.openai.com/v1/organization/spend_alerts/al_1');
            return null;
          });
      m.expectJson(
          body: alertBody,
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/organization/spend_alerts/al_1');
            return null;
          });
      final org = OpenAIOrganization(config);
      final a = await org.spendLimits
          .createAlert(thresholdAmount: 2500, recipients: ['fin@example.com']);
      expect(a.thresholdAmount, 2500);
      expect(a.currency, 'USD');
      expect((await org.spendLimits.retrieveAlert(alertId: 'al_1')).id, 'al_1');
      expect(
          (await org.spendLimits.updateAlert(
                  alertId: 'al_1',
                  thresholdAmount: 2500,
                  recipients: ['fin@example.com']))
              .id,
          'al_1');
    });
  });

  group('responses P0 fixes', () {
    test('status in_progress parses as inProgress', () {
      final r = OpenAiResponse.fromMap({'status': 'in_progress'});
      expect(r.status, OpenAiResponseStatus.inProgress);
    });

    test('compact sends model, not response_id', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'resp_2'},
          assertRequest: (r) {
            expect(r.url.toString(),
                'https://api.openai.com/v1/responses/compact');
            final b = decodedJsonBody(r);
            expect(b['model'], 'gpt-x');
            expect(b.containsKey('response_id'), isFalse);
            expect(b['previous_response_id'], 'resp_1');
            return null;
          });
      await OpenAIResponses(config)
          .compact(model: 'gpt-x', previousResponseId: 'resp_1');
    });
  });

  group('embeddings P0 fixes', () {
    test('base64 embedding string does not crash parse', () {
      final d = OpenAIEmbeddingsDataModel.fromMap(
          {'embedding': 'aGVsbG8=', 'index': 0});
      expect(d.embeddingBase64, 'aGVsbG8=');
      expect(d.embeddings, isEmpty);
    });

    test('token array input is sent', () async {
      final m = mock();
      m.expectJson(
          body: {
            'object': 'list',
            'data': [
              {
                'embedding': [0.1, 0.2],
                'index': 0
              }
            ],
            'usage': {'prompt_tokens': 2, 'total_tokens': 2},
          },
          assertRequest: (r) {
            expect(decodedJsonBody(r)['input'], [1, 2, 3]);
            return null;
          });
      await OpenAIEmbedding(config)
          .create(model: 'text-embedding-3-small', input: [1, 2, 3]);
    });
  });

  group('chat stored completions', () {
    test('list/update/delete', () async {
      final m = mock();
      m.expectJson(
          body: {
            'data': [
              {'id': 'chatcmpl_1', 'created': 1, 'choices': []}
            ],
            'has_more': false,
          },
          assertRequest: (r) {
            expect(r.method, 'GET');
            expect(r.url.toString(),
                startsWith('https://api.openai.com/v1/chat/completions?'));
            expect(r.url.queryParameters['model'], 'gpt-x');
            return null;
          });
      m.expectJson(
          body: {'id': 'chatcmpl_1', 'created': 1, 'choices': []},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/chat/completions/chatcmpl_1');
            expect(decodedJsonBody(r)['metadata'], {'k': 'v'});
            return null;
          });
      m.expectJson(
          body: {'id': 'chatcmpl_1', 'deleted': true},
          assertRequest: (r) {
            expect(r.method, 'DELETE');
            expect(r.url.toString(),
                'https://api.openai.com/v1/chat/completions/chatcmpl_1');
            return null;
          });
      final chat = OpenAIChat(config);
      final list = await chat.list(model: 'gpt-x');
      expect(list.single.id, 'chatcmpl_1');
      await chat.update(completionId: 'chatcmpl_1', metadata: {'k': 'v'});
      final del = await chat.delete(completionId: 'chatcmpl_1');
      expect(del['deleted'], isTrue);
    });
  });

  group('code-review fixes', () {
    test('skills single-file directory upload uses files[]', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'skill_dir1'},
          assertRequest: (r) {
            final req = r as http.MultipartRequest;
            expect(req.files.single.field, 'files[]');
            return null;
          });
      await OpenAISkills(config).create(files: [f1], directory: true);
    });

    test('skills single zip upload uses files field', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'skill_zip1'},
          assertRequest: (r) {
            final req = r as http.MultipartRequest;
            expect(req.files.single.field, 'files');
            expect(req.files.single.filename, 'skill.zip');
            return null;
          });
      await OpenAISkills(config).create(files: [
        const OpenAIFile(bytes: [9], fileName: 'skill.zip')
      ]);
    });

    test('chat list expands metadata map into metadata[key] query', () async {
      final m = mock();
      m.expectJson(
          body: {'data': [], 'has_more': false},
          assertRequest: (r) {
            expect(r.url.queryParameters['metadata[env]'], 'prod');
            return null;
          });
      await OpenAIChat(config).list(metadata: {'env': 'prod'});
    });

    test('embeddings base64 participates in equality', () {
      const a = OpenAIEmbeddingsDataModel(
          embeddings: [], index: 0, embeddingBase64: 'AAA=');
      const b = OpenAIEmbeddingsDataModel(
          embeddings: [], index: 0, embeddingBase64: 'BBB=');
      expect(a, isNot(b));
    });

    test('barrel exports name the new return model types', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'sv_1', 'skill_id': 'skill_1', 'version': '2'},
          assertRequest: (r) => null);
      // Why-prove-export annotations: types must resolve via the barrel only.
      // ignore: omit_local_variable_types
      final OpenAISkillVersionModel v = await OpenAISkills(config)
          .createVersion(skillId: 'skill_1', files: [f1]);
      expect(v.id, 'sv_1');

      m.expectJson(body: {
        'data': [
          {
            'id': 'cp_9',
            'object': 'checkpoint.permission',
            'created_at': 1,
            'project_id': 'proj_9',
          }
        ],
        'has_more': false,
      }, assertRequest: (r) => null);
      // ignore: omit_local_variable_types
      final OpenAIFineTuningCheckpointPermission p =
          (await OpenAIFineTuning(config)
                  .listCheckpointPermissions(checkpoint: 'ftm_1'))
              .single;
      expect(p.projectId, 'proj_9');

      m.expectJson(
          body: {'id': 'al_9', 'threshold_amount': 100},
          assertRequest: (r) => null);
      // ignore: omit_local_variable_types
      final OrgSpendAlert alert = await OpenAIOrganization(config)
          .spendLimits
          .createAlert(thresholdAmount: 100, recipients: ['a@b.c']);
      expect(alert.id, 'al_9');
    });

    test('createVoiceConsent required fields beat caller fields', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'cons_3'},
          assertRequest: (r) {
            final req = r as http.MultipartRequest;
            expect(req.fields['name'], 'Jane');
            expect(req.fields['language'], 'en-US');
            return null;
          });
      await OpenAIAudio(config).createVoiceConsent(
          file: f1,
          name: 'Jane',
          language: 'en-US',
          fields: {'name': 'spoofed', 'language': 'xx'});
    });

    test('listAlerts sends pagination query', () async {
      final m = mock();
      m.expectJson(
          body: {'data': [], 'has_more': false},
          assertRequest: (r) {
            expect(r.url.queryParameters['limit'], '5');
            expect(r.url.queryParameters['order'], 'asc');
            expect(r.url.queryParameters['after'], 'al_0');
            return null;
          });
      await OpenAIOrganization(config)
          .spendLimits
          .listAlerts(limit: 5, order: 'asc', after: 'al_0');
    });

    test('nested token list input is sent', () async {
      final m = mock();
      m.expectJson(
          body: {
            'object': 'list',
            'data': [
              {
                'embedding': [0.1],
                'index': 0
              }
            ],
            'usage': {'prompt_tokens': 1, 'total_tokens': 1},
          },
          assertRequest: (r) {
            expect(decodedJsonBody(r)['input'], [
              [1, 2],
              [3]
            ]);
            return null;
          });
      await OpenAIEmbedding(config)
          .create(model: 'text-embedding-3-small', input: [
        [1, 2],
        [3]
      ]);
    });
  });
}
