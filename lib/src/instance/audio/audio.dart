import 'dart:convert';
import 'dart:typed_data';

import 'package:dart_openai/src/core/builder/base_api_url.dart';
import 'package:dart_openai/src/core/networking/client.dart';

import '../../../dart_openai.dart';
import '../../core/base/audio/audio.dart';
import '../../core/constants/strings.dart';
import '../../core/utils/logger.dart';

/// {@template openai_audio}
/// This class is responsible for handling all audio requests, such as creating a transcription or translation for a given audio file.
/// {@endtemplate}
interface class OpenAIAudio implements OpenAIAudioBase {
  static const Set<OpenAIAudioVoice> _legacySpeechVoices = {
    OpenAIAudioVoice.alloy,
    OpenAIAudioVoice.ash,
    OpenAIAudioVoice.coral,
    OpenAIAudioVoice.echo,
    OpenAIAudioVoice.fable,
    OpenAIAudioVoice.nova,
    OpenAIAudioVoice.onyx,
    OpenAIAudioVoice.sage,
    OpenAIAudioVoice.shimmer,
  };

  @override
  String get endpoint => OpenAIStrings.endpoints.audio;

  /// Per-client configuration; when null, global statics are used.
  final OpenAIClientConfig? _config;

  /// {@macro openai_audio}
  OpenAIAudio([this._config]) {
    OpenAILogger.logEndpoint(endpoint);
  }

  /// Creates a transcription for a given audio file.
  ///
  /// [file] is the [OpenAIFile] audio which is the audio file to be transcribed.
  ///
  /// [model] is the model which to use for the transcription.
  ///
  /// [prompt] is an optional text to guide the model's style or continue a previous audio segment. The prompt should be in English.
  ///
  /// [responseFormat] is an optional format for the transcription. The default is [OpenAIAudioResponseFormat.json].
  ///
  /// [temperature] is the sampling temperature for the request.
  ///
  /// [language] is the language of the input audio. Supplying the input language in **ISO-639-1** format will improve accuracy and latency.
  ///
  /// [timestamp_granularities] The timestamp granularities to populate for this transcription. response_format must be set verbose_json to use timestamp granularities. Either: word or segment, both doesnt work.
  ///
  /// [chunkingStrategy] The chunking strategy to use for processing the audio file. Can be "auto" or server VAD configuration.
  ///
  /// Example:
  /// ```dart
  /// final transcription = await openai.audio.createTranscription(
  ///  file: await loadOpenAIFile("audio.mp3"),
  /// model: "whisper-1",
  /// prompt: "This is a prompt",
  /// responseFormat: OpenAIAudioResponseFormat.srt,
  /// temperature: 0.5,
  /// chunkingStrategy: OpenAIAudioChunkingConfig.auto(),
  /// );
  /// ```
  @override
  Future<OpenAITranscriptionGeneralModel> createTranscription({
    required OpenAIFile file,
    required String model,
    OpenAIAudioChunkingConfig? chunkingStrategy,
    String? language,
    String? prompt,
    OpenAIAudioResponseFormat? responseFormat,
    double? temperature,
    List<OpenAIAudioTimestampGranularity>? timestampGranularities,
    List<String>? include,
    List<String>? languages,
    List<String>? keywords,
    bool? stream,
    List<String>? knownSpeakerNames,
    List<String>? knownSpeakerReferences,
  }) async {
    if (stream == true) {
      throw ArgumentError(
          'stream: true is not supported by createTranscription (it would '
          'buffer the SSE body as one text blob). Streaming transcription '
          'is not implemented yet.');
    }
    return OpenAINetworkingClient.fileUpload(
      file: file,
      to: BaseApiUrlBuilder.buildFor(_config, '$endpoint/transcriptions'),
      body: {
        'model': model,
        if (prompt != null) 'prompt': prompt,
        if (responseFormat != null) 'response_format': responseFormat.name,
        if (temperature != null) 'temperature': temperature.toString(),
        if (language != null) 'language': language,
        if (chunkingStrategy != null)
          'chunking_strategy':
              chunkingStrategy.type == OpenAIAudioChunkingStrategy.auto
                  ? 'auto'
                  : jsonEncode(chunkingStrategy.toMap()),
      },
      repeatedFields: [
        if (timestampGranularities != null)
          for (final g in timestampGranularities)
            MapEntry('timestamp_granularities[]', g.name),
        if (include != null)
          for (final v in include) MapEntry('include[]', v),
        if (languages != null)
          for (final v in languages) MapEntry('languages[]', v),
        if (keywords != null)
          for (final v in keywords) MapEntry('keywords[]', v),
        if (knownSpeakerNames != null)
          for (final v in knownSpeakerNames)
            MapEntry('known_speaker_names[]', v),
        if (knownSpeakerReferences != null)
          for (final v in knownSpeakerReferences)
            MapEntry('known_speaker_references[]', v),
      ],
      onSuccess: (Map<String, dynamic> response) {
        if (responseFormat == OpenAIAudioResponseFormat.verbose_json) {
          return OpenAITranscriptionVerboseModel.fromMap(response);
        }
        if (responseFormat == OpenAIAudioResponseFormat.diarized_json) {
          return OpenAITranscriptionDiarizedModel.fromMap(response);
        }
        return OpenAITranscriptionModel.fromMap(response);
      },
      responseMapAdapter: (res) {
        return {'text': res};
      },
      config: _config,
    );
  }

  /// Creates a translation for a given audio file.
  ///
  /// [file] is the [OpenAIFile] audio which is the audio file to be transcribed.
  ///
  /// [model] is the model which to use for the transcription.
  ///
  /// [prompt] is an optional text to guide the model's style or continue a previous audio segment. The prompt should be in English.
  ///
  /// [responseFormat] is an optional format for the transcription. The default is [OpenAIAudioResponseFormat.json].
  ///
  /// [temperature] is the sampling temperature for the request.
  ///
  /// [chunkingStrategy] The chunking strategy to use for processing the audio file. Can be "auto" or server VAD configuration.
  ///
  /// Example:
  /// ```dart
  /// final translation = await openai.audio.createTranslation(
  /// file: await loadOpenAIFile("audio.mp3"),
  /// model: "whisper-1",
  /// prompt: "This is a prompt",
  /// responseFormat: OpenAIAudioResponseFormat.text,
  /// chunkingStrategy: OpenAIAudioChunkingConfig.auto(),
  /// );
  /// ```
  @override
  Future<String> createTranslation({
    required OpenAIFile file,
    required String model,
    String? prompt,
    OpenAIAudioResponseFormat? responseFormat,
    double? temperature,
  }) async {
    return OpenAINetworkingClient.fileUpload(
      file: file,
      to: BaseApiUrlBuilder.buildFor(_config, '$endpoint/translations'),
      body: {
        'model': model,
        if (prompt != null) 'prompt': prompt,
        if (responseFormat != null) 'response_format': responseFormat.name,
        if (temperature != null) 'temperature': temperature.toString(),
      },
      onSuccess: (Map<String, dynamic> response) {
        return response['text'] as String;
      },
      responseMapAdapter: (res) {
        try {
          final decoded = jsonDecode(res);

          if (decoded is Map<String, dynamic> && decoded.containsKey('text')) {
            return decoded;
          }
        } catch (_) {
          // Not JSON: fall through to the raw-text branch below.
        }

        return {'text': res};
      },
      config: _config,
    );
  }

  @override
  Future<Uint8List> createSpeech({
    required String model,
    required String input,
    required OpenAIAudioVoice voice,
    String? instructions,
    OpenAIAudioSpeechResponseFormat? responseFormat,
    double? speed,
    String? streamFormat,
    String? customVoiceId,
    String outputFileName = 'output',
    String? outputDirectory,
  }) async {
    if (customVoiceId == null) {
      _validateSpeechVoiceForModel(model: model, voice: voice);
    }
    _guardSpeechStreamFormat(streamFormat);

    return OpenAINetworkingClient.postAndExpectBytes(
      to: BaseApiUrlBuilder.buildFor(_config, '$endpoint/speech'),
      body: {
        'model': model,
        'input': input,
        'voice': customVoiceId != null ? {'id': customVoiceId} : voice.name,
        if (instructions != null) 'instructions': instructions,
        if (responseFormat != null) 'response_format': responseFormat.name,
        if (speed != null) 'speed': speed,
        if (streamFormat != null) 'stream_format': streamFormat,
      },
      outputFileExtension: responseFormat != null
          ? responseFormat.name
          : OpenAIAudioSpeechResponseFormat.mp3.name,
      outputDirectory: outputDirectory,
      outputFileName: outputFileName,
      config: _config,
    );
  }

  @override
  Future<Uint8List> createSpeechBytes({
    required String model,
    required String input,
    required OpenAIAudioVoice voice,
    String? instructions,
    OpenAIAudioSpeechResponseFormat? responseFormat,
    double? speed,
    String? streamFormat,
    String? customVoiceId,
  }) async {
    if (customVoiceId == null) {
      _validateSpeechVoiceForModel(model: model, voice: voice);
    }
    _guardSpeechStreamFormat(streamFormat);

    return OpenAINetworkingClient.postAndGetBytes(
      to: BaseApiUrlBuilder.buildFor(_config, '$endpoint/speech'),
      body: {
        'model': model,
        'input': input,
        'voice': customVoiceId != null ? {'id': customVoiceId} : voice.name,
        if (instructions != null) 'instructions': instructions,
        if (responseFormat != null) 'response_format': responseFormat.name,
        if (speed != null) 'speed': speed,
        if (streamFormat != null) 'stream_format': streamFormat,
      },
      config: _config,
    );
  }

  static void _guardSpeechStreamFormat(String? streamFormat) {
    if (streamFormat == null) return;
    if (streamFormat == 'sse') {
      throw ArgumentError(
          "streamFormat: 'sse' returns an event stream, not audio bytes; "
          'these methods return raw audio. Streaming speech is not '
          "implemented yet; omit streamFormat or use 'audio'.");
    }
    if (streamFormat != 'audio') {
      throw ArgumentError.value(
          streamFormat, 'streamFormat', "Must be 'audio' or 'sse'.");
    }
  }

  static void _validateSpeechVoiceForModel({
    required String model,
    required OpenAIAudioVoice voice,
  }) {
    final normalizedModel = model.trim().toLowerCase();

    if ((normalizedModel == 'tts-1' || normalizedModel == 'tts-1-hd') &&
        !_legacySpeechVoices.contains(voice)) {
      throw ArgumentError.value(
        voice.name,
        'voice',
        '${voice.name} is not supported by $model. '
            'Use one of alloy, ash, coral, echo, fable, nova, onyx, sage, or shimmer, '
            'or switch to gpt-4o-mini-tts for newer voices such as ballad, verse, marin, or cedar.',
      );
    }
  }

  /// Lists the available voices.
  ///
  /// Returns the raw voice entries as maps, since the schema varies between
  /// providers and API versions.
  Future<List<Map<String, dynamic>>> listVoices() async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildFor(_config, '$endpoint/voices'),
      onSuccess: (response) => (response['data'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList(),
      config: _config,
    );
  }

  /// Creates a voice from a text prompt (`type: prompt`).
  Future<OpenAIVoiceModel> createVoiceFromPrompt({
    required String name,
    required String prompt,
    String? scriptHint,
    String? model,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, '$endpoint/voices'),
      body: {
        'type': 'prompt',
        'name': name,
        'prompt': prompt,
        if (scriptHint != null) 'script_hint': scriptHint,
        if (model != null) 'model': model,
      },
      onSuccess: OpenAIVoiceModel.fromMap,
      config: _config,
    );
  }

  /// Creates a voice from a consent recording and an audio sample
  /// (multipart; `type: audio_sample`).
  Future<OpenAIVoiceModel> createVoiceFromConsent({
    required String name,
    required OpenAIFile audioSample,
    required String consentId,
  }) async {
    return OpenAINetworkingClient.fileUpload(
      file: audioSample,
      fileField: 'audio_sample',
      to: BaseApiUrlBuilder.buildFor(_config, '$endpoint/voices'),
      body: {
        'type': 'audio_sample',
        'name': name,
        'consent': consentId,
      },
      onSuccess: OpenAIVoiceModel.fromMap,
      config: _config,
    );
  }

  /// Deletes a custom voice by id. Returns the raw response map.
  Future<Map<String, dynamic>> deleteVoice({required String voiceId}) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(_config, '$endpoint/voices/$voiceId'),
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Lists the voice consents.
  ///
  /// Returns the raw response map.
  Future<Map<String, dynamic>> listVoiceConsents({
    String? after,
    int? limit,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: '$endpoint/voice_consents',
        query: {
          if (after != null) 'after': after,
          if (limit != null) 'limit': limit.toString(),
        },
        config: _config,
      ),
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Renames a voice consent (`POST /audio/voice_consents/{id}`).
  ///
  /// Returns the raw response map.
  Future<Map<String, dynamic>> updateVoiceConsent({
    required String consentId,
    required String name,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
          _config, '$endpoint/voice_consents/$consentId'),
      body: {'name': name},
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Retrieves a single voice consent by id.
  ///
  /// [consentId] is the id of the consent to retrieve.
  ///
  /// Returns the raw response map.
  Future<Map<String, dynamic>> getVoiceConsent({
    required String consentId,
  }) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(
          _config, '$endpoint/voice_consents/$consentId'),
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Uploads a consent audio file to create a voice consent.
  ///
  /// [file] is the [OpenAIFile] audio recording of the consent statement,
  /// sent as the `recording` multipart field. [name] and [language]
  /// (BCP 47, e.g. `en-US`) are required by the API.
  ///
  /// Example:
  /// ```dart
  /// final consent = await openai.audio.createVoiceConsent(
  ///   file: await loadOpenAIFile("consent.wav"),
  ///   name: "Jane Doe",
  ///   language: "en-US",
  /// );
  /// ```
  Future<Map<String, dynamic>> createVoiceConsent({
    required OpenAIFile file,
    required String name,
    required String language,
    Map<String, String> fields = const {},
  }) async {
    return OpenAINetworkingClient.fileUpload(
      file: file,
      to: BaseApiUrlBuilder.buildFor(_config, '$endpoint/voice_consents'),
      body: {...fields, 'name': name, 'language': language},
      fileField: 'recording',
      onSuccess: (Map<String, dynamic> response) {
        return response;
      },
      config: _config,
    );
  }

  /// Deletes a voice consent by id.
  ///
  /// [consentId] is the id of the consent to delete.
  ///
  /// Returns the raw response map.
  Future<Map<String, dynamic>> deleteVoiceConsent({
    required String consentId,
  }) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(
          _config, '$endpoint/voice_consents/$consentId'),
      onSuccess: (response) => response,
      config: _config,
    );
  }
}
