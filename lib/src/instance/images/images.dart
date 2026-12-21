import 'dart:convert';

import 'package:dart_openai/src/core/builder/base_api_url.dart';
import 'package:dart_openai/src/core/config/client_config.dart';
import 'package:dart_openai/src/core/enum.dart';
import 'package:dart_openai/src/core/io/openai_file.dart';
import 'package:dart_openai/src/core/models/image/image/image.dart';
import 'package:dart_openai/src/core/networking/client.dart';
import 'package:http/http.dart' as http;
import 'package:meta/meta.dart';

import '../../core/base/images/base.dart';
import '../../core/constants/strings.dart';
import '../../core/utils/logger.dart';

/// {@template openai_images}
/// The class that handles all the requests related to the images in the OpenAI API.
/// {@endtemplate}
@immutable
@protected
interface class OpenAIImages implements OpenAIImagesBase {
  @override
  String get endpoint => OpenAIStrings.endpoints.images;

  /// Per-client configuration; when null, global statics are used.
  final OpenAIClientConfig? _config;

  /// {@macro openai_images}
  OpenAIImages([this._config]) {
    OpenAILogger.logEndpoint(endpoint);
  }

  /// This function creates an image based on a given prompt.
  ///
  /// [model] is the model to use for generating the image.
  ///
  ///
  /// [prompt] is a text description of the desired image(s). The maximum length is 1000 characters.
  ///
  ///
  /// [n] is the number of images to generate. Must be between 1 and 10.
  ///
  ///
  /// [size] is the size of the generated images, each OpenAI model has a different set of available/allowed sizes:
  ///
  /// `dall-e-2` model only:
  /// - `OpenAIImageSize.size256`
  /// - `OpenAIImageSize.size512`
  /// `dall-e-2` or `dall-e-3` model:
  /// - `OpenAIImageSize.size1024`
  /// `dall-e-3` model only:
  /// - `OpenAIImageSize.size1792Horizontal`
  /// - `OpenAIImageSize.size1792Vertical`
  ///
  /// [responseFormat] is the format in which the generated images are returned. Must be one of :
  /// - `OpenAIImageResponseFormat.url`
  /// - `OpenAIImageResponseFormat.b64Json`
  ///
  /// [style] is the style of the generated images and is only available for the `dall-e-3` model. Must be one of:
  /// - `OpenAIImageStyle.vivid`
  /// - `OpenAIImageStyle.natural`
  ///
  /// [quality] is the quality of the generated images and is only available for the `dall-e-3` model. Must be one of:
  /// - `OpenAIImageQuality.hd`
  ///
  /// [user] is the user ID to associate with the request. This is used to prevent abuse of the API.
  ///
  ///
  /// Example:
  ///```dart
  /// OpenAIImageModel image = await OpenAI.instance.image.create(
  ///  prompt: 'create an image about the sea',
  ///  n: 1,
  ///  size: OpenAIImageSize.size1024,
  ///  responseFormat: OpenAIImageResponseFormat.url,
  /// );
  ///```
  @override
  Future<OpenAIImageModel> create({
    required String prompt,
    String? background,
    String? model,
    String? moderation,
    int? n,
    int? outputCompression,
    OpenAIImageModelOutputFormat? outputFormat,
    int? partialImages,
    OpenAIImageQuality? quality,
    OpenAIImageResponseFormat? responseFormat,
    OpenAIImageSize? size,
    OpenAIImageStyle? style,
    String? user,
    bool? stream,
    String? safetyIdentifier,
    int? frameCount,
    int? frameDurationMs,
    String? complexity,
    Map<String, dynamic>? svg,
    http.Client? client,
  }) async {
    if (stream == true) {
      throw ArgumentError(
          'stream: true is not supported by create(); use createStream() '
          'for streamed image generation events.');
    }
    const generations = '/generations';

    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, endpoint + generations),
      onSuccess: OpenAIImageModel.fromMap,
      body: {
        if (model != null) 'model': model,
        'prompt': prompt,
        if (n != null) 'n': n,
        if (size != null) 'size': size.value,
        if (responseFormat != null) 'response_format': responseFormat.value,
        if (user != null) 'user': user,
        if (background != null) 'background': background,
        if (moderation != null) 'moderation': moderation,
        if (outputCompression != null) 'output_compression': outputCompression,
        if (outputFormat != null) 'output_format': outputFormat.name,
        if (partialImages != null) 'partial_images': partialImages,
        if (style != null) 'style': style.name,
        if (stream != null) 'stream': stream,
        if (safetyIdentifier != null) 'safety_identifier': safetyIdentifier,
        if (frameCount != null) 'frame_count': frameCount,
        if (frameDurationMs != null) 'frame_duration_ms': frameDurationMs,
        if (complexity != null) 'complexity': complexity,
        if (svg != null) 'svg': svg,
      },
      client: client,
      config: _config,
    );
  }

  /// Creates an edited or extended image given an original image and a prompt.
  ///
  /// [model] is the model to use for generating the image.
  ///
  ///
  /// [image] to edit. Must be a valid PNG file, less than 4MB, and square. If mask is not provided, image must have transparency, which will be used as the mask.
  ///
  ///
  /// [mask] defines an additional image whose fully transparent areas (e.g. where alpha is zero) indicate where image should be edited. Must be a valid PNG file, less than 4MB, and have the same dimensions as image.
  ///
  ///
  /// [prompt] A text description of the desired image(s). The maximum length is 1000 characters.
  ///
  /// [n] is the number of images to generate. Must be between 1 and 10.
  ///
  ///
  /// [size] is the size of the generated images. Must be one of :
  /// - `OpenAIImageSize.size256`
  /// - `OpenAIImageSize.size512`
  /// - `OpenAIImageSize.size1024`
  ///
  ///
  /// [responseFormat] is the format in which the generated images are returned. Must be one of :
  /// - `OpenAIImageResponseFormat.url`
  /// - `OpenAIImageResponseFormat.b64Json`
  ///
  ///
  ///
  /// [user] is the user ID to associate with the request. This is used to prevent abuse of the API.
  ///
  ///
  /// Example:
  ///```dart
  /// OpenAIImageModel imageEdit = await OpenAI.instance.image.edit(
  ///  file: await loadOpenAIFile(/* IMAGE PATH HERE */),
  ///  mask: File(/* MASK PATH HERE */),
  ///  prompt: "mask the image with a dinosaur in the image",
  ///  n: 1,
  ///  size: OpenAIImageSize.size1024,
  ///  responseFormat: OpenAIImageResponseFormat.url,
  /// );
  ///```
  @override
  Future<OpenAIImageModel> edit({
    required OpenAIFile image,
    required String prompt,
    String? background,
    OpenAIImageInputFidelity? inputFidelity,
    OpenAIFile? mask,
    String? model,
    int? n,
    int? outputCompression,
    OpenAIImageModelOutputFormat? outputFormat,
    int? partialImages,
    OpenAIImageQuality? quality,
    OpenAIImageResponseFormat? responseFormat,
    OpenAIImageSize? size,
    String? user,
    bool? stream,
    String? safetyIdentifier,
    String? moderation,
    int? frameCount,
    int? frameDurationMs,
    String? complexity,
    Map<String, dynamic>? svg,
    String? encryptedEditState,
    String? markup,
  }) async {
    if (stream == true) {
      throw ArgumentError(
          'stream: true is not supported by edit(); streamed image edits '
          'are not implemented yet.');
    }
    const edit = '/edits';

    // Multipart svg options are flattened to svg[key] fields (spec).
    final svgFields = <String, String>{
      if (svg != null)
        for (final e in svg.entries)
          'svg[${e.key}]':
              e.value is String || e.value is num || e.value is bool
                  ? '${e.value}'
                  : jsonEncode(e.value),
    };

    return await OpenAINetworkingClient.imageEditForm<OpenAIImageModel>(
        image: image,
        mask: mask,
        body: {
          ...svgFields,
          if (model != null) 'model': model,
          'prompt': prompt,
          if (n != null) 'n': n.toString(),
          if (size != null) 'size': size.value,
          if (responseFormat != null) 'response_format': responseFormat.value,
          if (background != null) 'background': background,
          if (inputFidelity != null) 'input_fidelity': inputFidelity.name,
          if (outputCompression != null)
            'output_compression': outputCompression.toString(),
          if (partialImages != null) 'partial_images': partialImages.toString(),
          if (outputFormat != null) 'output_format': outputFormat.name,
          if (quality != null) 'quality': quality.value,
          if (user != null) 'user': user,
          if (stream != null) 'stream': stream.toString(),
          if (safetyIdentifier != null) 'safety_identifier': safetyIdentifier,
          if (moderation != null) 'moderation': moderation,
          if (frameCount != null) 'frame_count': frameCount.toString(),
          if (frameDurationMs != null)
            'frame_duration_ms': frameDurationMs.toString(),
          if (complexity != null) 'complexity': complexity,
          if (encryptedEditState != null)
            'encrypted_edit_state': encryptedEditState,
          if (markup != null) 'markup': markup,
        },
        onSuccess: (Map<String, dynamic> response) {
          return OpenAIImageModel.fromMap(response);
        },
        to: BaseApiUrlBuilder.buildFor(_config, endpoint + edit),
        config: _config);
  }

  /// Creates a variation of a given image.
  ///
  ///
  /// [model] is the model to use for generating the image.
  ///
  ///
  /// [image] to use as the basis for the variation(s). Must be a valid PNG file, less than 4MB, and square.
  ///
  ///
  /// [n] is the number of images to generate. Must be between 1 and 10.
  ///
  ///
  /// [size] is the size of the generated images. Must be one of :
  /// - `OpenAIImageSize.size256`
  /// - `OpenAIImageSize.size512`
  /// - `OpenAIImageSize.size1024`
  ///
  ///
  /// [responseFormat] is the format in which the generated images are returned. Must be one of :
  /// - `OpenAIImageResponseFormat.url`
  /// - `OpenAIImageResponseFormat.b64Json`
  ///
  ///
  /// [user] is the user ID to associate with the request. This is used to prevent abuse of the API.
  ///
  ///
  /// Example:
  /// ```dart
  /// OpenAIImageModel imageVariation = await OpenAI.instance.image.variation(
  /// image: File(/* IMAGE PATH HERE */),
  /// n: 1,
  /// size: OpenAIImageSize.size1024,
  /// responseFormat: OpenAIImageResponseFormat.url,
  /// );
  /// ```
  @override
  Future<List<OpenAIImageData>> variation({
    required OpenAIFile image,
    String? model,
    int? n,
    OpenAIImageResponseFormat? responseFormat,
    OpenAIImageSize? size,
    String? user,
  }) async {
    final res = await variationResponse(
      image: image,
      model: model,
      n: n,
      responseFormat: responseFormat,
      size: size,
      user: user,
    );
    return res.data;
  }

  /// Like [variation] but returns the full images response wrapper
  /// (created/background/usage), not just the data list.
  @override
  Future<OpenAIImageModel> variationResponse({
    required OpenAIFile image,
    String? model,
    int? n,
    OpenAIImageResponseFormat? responseFormat,
    OpenAIImageSize? size,
    String? user,
  }) async {
    const variations = '/variations';

    return OpenAINetworkingClient.imageVariationForm<OpenAIImageModel>(
        image: image,
        body: {
          if (model != null) 'model': model,
          if (n != null) 'n': n.toString(),
          if (size != null) 'size': size.value,
          if (responseFormat != null) 'response_format': responseFormat.value,
          if (user != null) 'user': user,
        },
        onSuccess: OpenAIImageModel.fromMap,
        to: BaseApiUrlBuilder.buildFor(_config, endpoint + variations),
        config: _config);
  }

  /// Creates images with streaming partial results (gpt-image-1).
  ///
  /// Emits decoded event maps; `type` is either
  /// `image_generation.partial_image` (with a base64 `b64_json` field) or the
  /// final completed event carrying the full result.
  Stream<Map<String, dynamic>> createStream({
    required String model,
    required String prompt,
    int? n,
    String? size,
    String? quality,
    Map<String, dynamic>? extraParams,
    http.Client? client,
  }) {
    return OpenAINetworkingClient.postStream<Map<String, dynamic>>(
      to: BaseApiUrlBuilder.buildFor(_config, '$endpoint/generations'),
      body: {
        'model': model,
        'prompt': prompt,
        'stream': true,
        if (n != null) 'n': n,
        if (size != null) 'size': size,
        if (quality != null) 'quality': quality,
        ...?extraParams,
      },
      onSuccess: (event) => event,
      client: client,
      config: _config,
    );
  }
}
