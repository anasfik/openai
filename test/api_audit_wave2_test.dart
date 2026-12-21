import 'dart:convert';

import 'package:dart_openai/dart_openai.dart';
import 'package:dart_openai/src/core/networking/client.dart';
import 'package:dart_openai/src/instance/audio/audio.dart';
import 'package:dart_openai/src/instance/chat/chat.dart';
import 'package:dart_openai/src/instance/containers/container_files.dart';
import 'package:dart_openai/src/instance/evals/evals.dart';
import 'package:dart_openai/src/instance/fine_tuning/fine_tuning.dart';
import 'package:dart_openai/src/instance/images/images.dart';
import 'package:dart_openai/src/instance/realtime/realtime.dart';
import 'package:dart_openai/src/instance/responses/responses.dart';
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

  const imgFile = OpenAIFile(bytes: [1, 2, 3], fileName: 'in.png');
  const audioFile = OpenAIFile(bytes: [1, 2, 3], fileName: 'a.mp3');

  final chatBody = {
    'id': 'chatcmpl-1',
    'object': 'chat.completion',
    'created': 1750000000,
    'model': 'gpt-4o',
    'choices': [
      {
        'index': 0,
        'message': {'role': 'assistant', 'content': 'hi'},
        'delta': {'role': 'assistant', 'content': 'hi'},
        'finish_reason': 'stop',
      }
    ],
    'usage': {'prompt_tokens': 1, 'completion_tokens': 1, 'total_tokens': 2},
  };

  final responseBody = {
    'id': 'resp_1',
    'object': 'response',
    'created_at': 1750000000,
    'completed_at': 1750000005,
    'model': 'gpt-4o',
    'status': 'completed',
    'output': [],
    'user': 'user_9',
    'prompt_cache_retention': '24h',
    'usage': {
      'input_tokens': 3,
      'output_tokens': 2,
      'total_tokens': 5,
    },
  };

  group('chat create spec params', () {
    test('sends all new typed params', () async {
      final m = mock();
      m.expectJson(
          body: chatBody,
          assertRequest: (r) {
            final b = decodedJsonBody(r);
            expect(b['metadata'], {'k': 'v'});
            expect(b['safety_identifier'], 'sid');
            expect(b['prompt_cache_key'], 'pck');
            expect(b['prompt_cache_retention'], '24h');
            expect(b['prompt_cache_options'], {'mode': 'explicit'});
            expect(b['service_tier'], 'flex');
            expect(b['modalities'], ['text', 'audio']);
            expect(b['verbosity'], 'low');
            expect(b['store'], true);
            expect(b['moderation'], {'mode': 'auto'});
            expect(b['parallel_tool_calls'], false);
            expect(b['prediction'], {'type': 'content', 'content': 'x'});
            expect(b['function_call'], 'auto');
            expect(b['functions'], [
              {'name': 'f'}
            ]);
            expect(b['web_search_options'], {'search_context_size': 'low'});
            expect(b['audio'], {'voice': 'alloy', 'format': 'wav'});
            return null;
          });
      await OpenAIChat(config).create(
        model: 'gpt-4o',
        messages: [
          OpenAIChatCompletionChoiceMessageModel.textContent(
              role: OpenAIChatMessageRole.user, text: 'hi')
        ],
        metadata: {'k': 'v'},
        safetyIdentifier: 'sid',
        promptCacheKey: 'pck',
        promptCacheRetention: '24h',
        promptCacheOptions: {'mode': 'explicit'},
        serviceTier: 'flex',
        modalities: ['text', 'audio'],
        verbosity: 'low',
        store: true,
        moderation: {'mode': 'auto'},
        parallelToolCalls: false,
        prediction: {'type': 'content', 'content': 'x'},
        functionCall: 'auto',
        functions: [
          {'name': 'f'}
        ],
        webSearchOptions: {'search_context_size': 'low'},
        audio: {'voice': 'alloy', 'format': 'wav'},
      );
    });

    test('createStream sends top_logprobs and new params', () async {
      final m = mock();
      m.expectSse(
          dataEvents: [jsonEncode(chatBody)],
          assertRequest: (r) {
            final b = decodedJsonBody(r);
            expect(b['stream'], true);
            expect(b['top_logprobs'], 2);
            expect(b['logprobs'], true);
            expect(b['metadata'], {'k': 'v'});
            expect(b['safety_identifier'], 'sid');
            expect(b['service_tier'], 'flex');
            expect(b['store'], true);
            return null;
          });
      await OpenAIChat(config)
          .createStream(
            model: 'gpt-4o',
            messages: [
              OpenAIChatCompletionChoiceMessageModel.textContent(
                  role: OpenAIChatMessageRole.user, text: 'hi')
            ],
            logprobs: true,
            topLogprobs: 2,
            metadata: {'k': 'v'},
            safetyIdentifier: 'sid',
            serviceTier: 'flex',
            store: true,
          )
          .toList();
    });

    test('createRemoteFunctionStream sends top_logprobs', () async {
      final m = mock();
      m.expectSse(
          dataEvents: [jsonEncode(chatBody)],
          assertRequest: (r) {
            final b = decodedJsonBody(r);
            expect(b['top_logprobs'], 3);
            expect(b['logprobs'], true);
            return null;
          });
      await OpenAIChat(config)
          .createRemoteFunctionStream(
            model: 'gpt-4o',
            messages: [
              OpenAIChatCompletionChoiceMessageModel.textContent(
                  role: OpenAIChatMessageRole.assistant, text: 'hi')
            ],
            logprobs: true,
            topLogprobs: 3,
          )
          .toList();
    });
  });

  group('chat message model', () {
    test('developer role serializes', () {
      final msg = OpenAIChatCompletionChoiceMessageModel.textContent(
          role: OpenAIChatMessageRole.developer, text: 'rules');
      expect(msg.toMap()['role'], 'developer');
    });

    test('fromMap parses refusal/audio/function_call and round-trips', () {
      final m = OpenAIChatCompletionChoiceMessageModel.fromMap({
        'role': 'assistant',
        'content': null,
        'refusal': 'nope',
        'audio': {'id': 'aud_1'},
        'function_call': {'name': 'f', 'arguments': '{}'},
      });
      expect(m.refusal, 'nope');
      expect(m.audio, {'id': 'aud_1'});
      expect(m.functionCall, {'name': 'f', 'arguments': '{}'});
      final out = m.toMap();
      expect(out['refusal'], 'nope');
      expect(out['audio'], {'id': 'aud_1'});
      expect(out['function_call'], {'name': 'f', 'arguments': '{}'});
    });
  });

  group('responses spec params', () {
    test('create sends new params + extraParams', () async {
      final m = mock();
      m.expectJson(
          body: responseBody,
          assertRequest: (r) {
            final b = decodedJsonBody(r);
            expect(b['user'], 'u1');
            expect(b['prompt_cache_retention'], '24h');
            expect(b['prompt_cache_options'], {'mode': 'explicit'});
            expect(b['background_options'], {'kind': 'x'});
            expect(b['access_programs'], {'program': 'p'});
            expect(b['storage_routing'], {'region': 'eu'});
            expect(b['image'], {'model': 'gpt-image-1'});
            expect(b['moderation'], {
              'model': 'omni-moderation-latest',
              'policy': {'type': 'x'}
            });
            expect(b['context_management'], [
              {'type': 'compaction'}
            ]);
            expect(b['custom_escape'], 42);
            return null;
          });
      await OpenAIResponses(config).create(
        input: 'hi',
        model: 'gpt-4o',
        user: 'u1',
        promptCacheRetention: '24h',
        promptCacheOptions: {'mode': 'explicit'},
        backgroundOptions: {'kind': 'x'},
        accessPrograms: {'program': 'p'},
        storageRouting: {'region': 'eu'},
        image: {'model': 'gpt-image-1'},
        moderation: {
          'model': 'omni-moderation-latest',
          'policy': {'type': 'x'}
        },
        contextManagement: [
          {'type': 'compaction'}
        ],
        extraParams: {'custom_escape': 42},
      );
    });

    test('createStream parity params', () async {
      final m = mock();
      m.expectSse(
          dataEvents: [jsonEncode(responseBody)],
          assertRequest: (r) {
            final b = decodedJsonBody(r);
            expect(b['stream'], true);
            expect(b['background'], true);
            expect(b['max_output_tokens'], 100);
            expect(b['max_tool_calls'], 3);
            expect(b['prompt'], {'id': 'p1'});
            expect(b['prompt_cache_key'], 'pck');
            expect(b['safety_identifier'], 'sid');
            expect(b['service_tier'], 'flex');
            expect(b['top_logprobs'], 2);
            expect(b['user'], 'u1');
            expect(b['esc'], 1);
            return null;
          });
      await OpenAIResponses(config)
          .createStream(
            input: 'hi',
            model: 'gpt-4o',
            background: true,
            maxOutputTokens: 100,
            maxToolCalls: 3,
            prompt: {'id': 'p1'},
            promptCacheKey: 'pck',
            safetyIdentifier: 'sid',
            serviceTier: 'flex',
            topLogprobs: 2,
            user: 'u1',
            extraParams: {'esc': 1},
          )
          .toList();
    });

    test('compact sends tools/image/prompt_cache_options', () async {
      final m = mock();
      m.expectJson(
          body: responseBody,
          assertRequest: (r) {
            final b = decodedJsonBody(r);
            expect(b['tools'], [
              {'type': 'web_search'}
            ]);
            expect(b['image'], {'model': 'gpt-image-1'});
            expect(b['prompt_cache_options'], {'mode': 'explicit'});
            return null;
          });
      await OpenAIResponses(config).compact(
        model: 'gpt-4o',
        tools: [
          {'type': 'web_search'}
        ],
        image: {'model': 'gpt-image-1'},
        promptCacheOptions: {'mode': 'explicit'},
      );
    });

    test('OpenAiResponse parses object/completedAt/user/promptCacheRetention',
        () {
      final r = OpenAiResponse.fromMap(responseBody);
      expect(r.object, 'response');
      expect(r.completedAt,
          DateTime.fromMillisecondsSinceEpoch(1750000005 * 1000));
      expect(r.user, 'user_9');
      expect(r.promptCacheRetention, '24h');
    });
  });

  group('images spec params', () {
    test('create sends stream/safety/frame/complexity/svg + gif format',
        () async {
      final m = mock();
      m.expectJson(
          body: {
            'created': 1750000000,
            'data': [
              {'b64_json': 'AA=='}
            ]
          },
          assertRequest: (r) {
            final b = decodedJsonBody(r);
            expect(b['safety_identifier'], 'sid');
            expect(b['frame_count'], 8);
            expect(b['frame_duration_ms'], 120);
            expect(b['complexity'], 'low');
            expect(b['svg'], {'model': 'gpt-image-1'});
            expect(b['output_format'], 'gif');
            return null;
          });
      await OpenAIImages(config).create(
        prompt: 'a cat',
        safetyIdentifier: 'sid',
        frameCount: 8,
        frameDurationMs: 120,
        complexity: 'low',
        svg: {'model': 'gpt-image-1'},
        outputFormat: OpenAIImageModelOutputFormat.gif,
      );
    });

    test('edit sends multipart spec fields', () async {
      final m = mock();
      m.expectJson(
          body: {
            'created': 1750000000,
            'data': [
              {'b64_json': 'AA=='}
            ]
          },
          assertRequest: (r) {
            final f = multipartFields(r);
            expect(f['safety_identifier'], 'sid');
            expect(f['moderation'], 'low');
            expect(f['frame_count'], '4');
            expect(f['frame_duration_ms'], '100');
            expect(f['complexity'], 'medium');
            expect(f['svg[model]'], 'gpt-image-1');
            expect(f.containsKey('svg'), isFalse);
            expect(f['encrypted_edit_state'], 'enc-state');
            expect(f['markup'], '<svg/>');
            return null;
          });
      await OpenAIImages(config).edit(
        image: imgFile,
        prompt: 'edit it',
        safetyIdentifier: 'sid',
        moderation: 'low',
        frameCount: 4,
        frameDurationMs: 100,
        complexity: 'medium',
        svg: {'model': 'gpt-image-1'},
        encryptedEditState: 'enc-state',
        markup: '<svg/>',
      );
    });

    test('variationResponse returns full ImagesResponse wrapper', () async {
      final m = mock();
      m.expectJson(body: {
        'created': 1750000000,
        'background': 'opaque',
        'data': [
          {'b64_json': 'AA=='}
        ]
      });
      final res = await OpenAIImages(config).variationResponse(image: imgFile);
      expect(res.data, hasLength(1));
      expect(res.background, 'opaque');
    });
  });

  group('audio spec params', () {
    test('speech sends stream_format and custom voice id object', () async {
      final m = mock();
      m.expectRaw(
          body: 'RIFFxxxx',
          assertRequest: (r) {
            final b = decodedJsonBody(r);
            expect(b['stream_format'], 'audio');
            expect(b['voice'], {'id': 'voice_custom_1'});
            return null;
          });
      await OpenAIAudio(config).createSpeechBytes(
        model: 'gpt-4o-mini-tts',
        input: 'hello',
        voice: OpenAIAudioVoice.marin,
        streamFormat: 'audio',
        customVoiceId: 'voice_custom_1',
      );
    });

    test('new voice/format enum values exist with spec names', () {
      expect(OpenAIAudioVoice.marin.name, 'marin');
      expect(OpenAIAudioVoice.cedar.name, 'cedar');
      expect(OpenAIAudioResponseFormat.diarized_json.name, 'diarized_json');
    });

    test('transcription sends languages/keywords/stream/speaker fields',
        () async {
      final m = mock();
      m.expectJson(
          body: {'text': 'hello'},
          assertRequest: (r) {
            final body = (r as http.Request).body;
            expect('name="languages[]"'.allMatches(body), hasLength(2));
            expect('name="keywords[]"'.allMatches(body), hasLength(2));
            expect(
                'name="known_speaker_names[]"'.allMatches(body), hasLength(2));
            expect('name="known_speaker_references[]"'.allMatches(body),
                hasLength(1));
            expect(body, contains('en'));
            expect(body, contains('ref1'));
            return null;
          });
      await OpenAIAudio(config).createTranscription(
        file: audioFile,
        model: 'gpt-4o-transcribe-diarize',
        languages: ['en', 'fr'],
        keywords: ['alpha', 'beta'],
        knownSpeakerNames: ['Alice', 'Bob'],
        knownSpeakerReferences: ['ref1'],
      );
    });
  });

  group('wave-B path fixes', () {
    test('realtime hangupCall POSTs /hangup', () async {
      final m = mock();
      m.expectJson(
          body: {'ok': true},
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/realtime/calls/call_1/hangup');
            return null;
          });
      await OpenAIRealtime(config).hangupCall(callId: 'call_1');
    });

    test('evals cancel POSTs .../cancel', () async {
      final m = mock();
      m.expectJson(
          body: {
            'id': 'evalrun_1',
            'data_source': {'type': 'logs'}
          },
          assertRequest: (r) {
            expect(r.method, 'POST');
            expect(r.url.toString(),
                'https://api.openai.com/v1/evals/eval_1/runs/evalrun_1/cancel');
            return null;
          });
      await OpenAIEvals(config).cancel(evalId: 'eval_1', runId: 'evalrun_1');
    });

    test('container files create has no double slash', () async {
      final m = mock();
      m.expectJson(
          body: {
            'id': 'file_1',
            'container_id': 'cntr_1',
            'path': '/tmp/in.png',
            'bytes': 3,
            'created_at': 1750000000,
            'source': 'user'
          },
          assertRequest: (r) {
            expect(r.url.toString(),
                contains('https://api.openai.com/v1/containers/cntr_1/files'));
            expect(r.url.toString(), isNot(contains('//files')));
            expect(r.url.toString(), isNot(contains('containers//')));
            return null;
          });
      await OpenAIContainerFiles(config)
          .create(containerId: 'cntr_1', file: imgFile);
    });

    test('fine_tuning create sends integrations', () async {
      final m = mock();
      m.expectJson(
          body: {'id': 'ftjob_1'},
          assertRequest: (r) {
            final b = decodedJsonBody(r);
            expect(b['integrations'], [
              {
                'type': 'wandb',
                'wandb': {'project': 'p'}
              }
            ]);
            return null;
          });
      await OpenAIFineTuning(config).create(
        model: 'gpt-4o',
        trainingFile: 'file_train',
        integrations: [
          {
            'type': 'wandb',
            'wandb': {'project': 'p'}
          }
        ],
      );
    });
  });

  // Silence unused import lint in case http types only used via helpers.
  test('sanity', () {
    expect(http.Client, isNotNull);
  });
}
