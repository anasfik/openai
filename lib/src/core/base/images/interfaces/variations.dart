import '../../../../../dart_openai.dart';

abstract class VariationInterface {
  Future<List<OpenAIImageData>> variation({
    required OpenAIFile image,
    String? model,
    int? n,
    OpenAIImageSize? size,
    OpenAIImageResponseFormat? responseFormat,
    String? user,
  });

  Future<OpenAIImageModel> variationResponse({
    required OpenAIFile image,
    String? model,
    int? n,
    OpenAIImageResponseFormat? responseFormat,
    OpenAIImageSize? size,
    String? user,
  });
}
