import 'dart:convert';

import 'package:dart_openai/dart_openai.dart';
import 'package:dart_openai/src/core/base/images/base.dart';
import 'package:dart_openai/src/core/networking/client.dart';
import 'package:dart_openai/src/instance/audio/audio.dart';
import 'package:dart_openai/src/instance/fine_tuning/fine_tuning.dart';
import 'package:dart_openai/src/instance/images/images.dart';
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

  const audioFile = OpenAIFile(bytes: [1, 2, 3], fileName: 'a.mp3');
  const imgFile = OpenAIFile(bytes: [1, 2, 3], fileName: 'in.png');

  group('fine-tuning integrations array', () {
    test('sends integrations as array with type wandb', () async {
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

  group('stream guards', () {
    test('images create stream:true throws ArgumentError', () async {
      mock();
      await expectLater(
        OpenAIImages(config).create(prompt: 'cat', stream: true),
        throwsArgumentError,
      );
    });

    test('images edit stream:true throws ArgumentError', () async {
      mock();
      await expectLater(
        OpenAIImages(config).edit(image: imgFile, prompt: 'e', stream: true),
        throwsArgumentError,
      );
    });

    test('transcription stream:true throws ArgumentError', () async {
      mock();
      await expectLater(
        OpenAIAudio(config).createTranscription(
          file: audioFile,
          model: 'gpt-4o-transcribe',
          stream: true,
        ),
        throwsArgumentError,
      );
    });

    test('speech streamFormat sse throws ArgumentError', () async {
      mock();
      await expectLater(
        OpenAIAudio(config).createSpeechBytes(
          model: 'gpt-4o-mini-tts',
          input: 'hi',
          voice: OpenAIAudioVoice.marin,
          streamFormat: 'sse',
        ),
        throwsArgumentError,
      );
    });

    test('speech streamFormat audio sends body', () async {
      final m = mock();
      m.expectRaw(
          body: 'RIFFxxxx',
          assertRequest: (r) {
            final b = decodedJsonBody(r);
            expect(b['stream_format'], 'audio');
            return null;
          });
      await OpenAIAudio(config).createSpeechBytes(
        model: 'gpt-4o-mini-tts',
        input: 'hi',
        voice: OpenAIAudioVoice.marin,
        streamFormat: 'audio',
      );
    });
  });

  group('diarized transcription', () {
    test('diarized_json routes to diarized model with speakers', () async {
      final m = mock();
      m.expectJson(body: {
        'text': 'hello there',
        'segments': [
          {'speaker': 'A', 'start': 0.0, 'end': 1.5, 'text': 'hello'},
          {'speaker': 'B', 'start': 1.5, 'end': 3.0, 'text': 'there'},
        ],
      });
      final res = await OpenAIAudio(config).createTranscription(
        file: audioFile,
        model: 'gpt-4o-transcribe-diarize',
        responseFormat: OpenAIAudioResponseFormat.diarized_json,
      );
      expect(res, isA<OpenAITranscriptionDiarizedModel>());
      final d = res as OpenAITranscriptionDiarizedModel;
      expect(d.segments, hasLength(2));
      expect(d.segments!.first.speaker, 'A');
      expect(d.segments!.last.text, 'there');
    });
  });

  group('repeated multipart array fields', () {
    test('speaker references with commas stay intact as separate parts',
        () async {
      final m = mock();
      const ref1 = 'data:audio/wav;base64,AAA,BBB';
      const ref2 = 'data:audio/wav;base64,CCC,DDD';
      m.expectJson(
          body: {'text': 'hi'},
          assertRequest: (r) {
            final body = (r as http.Request).body;
            expect('name="known_speaker_references[]"'.allMatches(body),
                hasLength(2));
            expect(body, contains(ref1));
            expect(body, contains(ref2));
            expect('name="languages[]"'.allMatches(body), hasLength(2));
            return null;
          });
      await OpenAIAudio(config).createTranscription(
        file: audioFile,
        model: 'gpt-4o-transcribe-diarize',
        languages: ['en', 'fr'],
        knownSpeakerReferences: [ref1, ref2],
      );
    });
  });

  group('responses createStream parity', () {
    test('createStream sends new spec params incl moderation object', () async {
      final m = mock();
      m.expectSse(
          dataEvents: [
            jsonEncode({'id': 'resp_1', 'status': 'completed'})
          ],
          assertRequest: (r) {
            final b = decodedJsonBody(r);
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
            return null;
          });
      await OpenAIResponses(config).createStream(
        input: 'hi',
        model: 'gpt-4o',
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
      ).toList();
    });
  });

  group('chat message equality', () {
    test('messages differing by refusal/audio/functionCall are not equal', () {
      const base = OpenAIChatCompletionChoiceMessageModel(
        role: OpenAIChatMessageRole.assistant,
        content: null,
      );
      const withRefusal = OpenAIChatCompletionChoiceMessageModel(
        role: OpenAIChatMessageRole.assistant,
        content: null,
        refusal: 'no',
      );
      const withAudio = OpenAIChatCompletionChoiceMessageModel(
        role: OpenAIChatMessageRole.assistant,
        content: null,
        audio: {'id': 'a1'},
      );
      expect(withRefusal == base, isFalse);
      expect(withAudio == base, isFalse);
      expect(withRefusal.hashCode == base.hashCode, isFalse);
    });
  });

  group('images interface', () {
    test('variationResponse callable through OpenAIImagesBase', () async {
      final m = mock();
      m.expectJson(body: {
        'created': 1750000000,
        'data': [
          {'b64_json': 'AA=='}
        ]
      });
      final OpenAIImagesBase images = OpenAIImages(config);
      final res = await images.variationResponse(image: imgFile);
      expect(res.data, hasLength(1));
    });
  });
}
