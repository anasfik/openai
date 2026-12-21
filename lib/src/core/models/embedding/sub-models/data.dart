import 'package:collection/collection.dart';
import 'package:meta/meta.dart';

/// {@template openai_embeddings_data_model}
/// This class is used to represent the data returned by an OpenAI embeddings request.
/// {@endtemplate}
@immutable
final class OpenAIEmbeddingsDataModel {
  /// The embedding of the text (empty when encoding_format is base64).
  final List<double> embeddings;

  /// Raw base64 embedding, present when encoding_format is base64.
  final String? embeddingBase64;

  /// The index of the text.
  final int index;

  /// Weither the embeddings have at least one item in [embeddings].
  bool get haveEmbeddings => embeddings.isNotEmpty;

  @override
  int get hashCode =>
      embeddings.hashCode ^ index.hashCode ^ embeddingBase64.hashCode;

  /// {@macro openai_embeddings_data_model}
  const OpenAIEmbeddingsDataModel({
    required this.embeddings,
    required this.index,
    this.embeddingBase64,
  });

  /// {@macro openai_embeddings_data_model}
  /// This method is used to convert a [Map<String, dynamic>] object to a [OpenAIEmbeddingsDataModel] object.
  factory OpenAIEmbeddingsDataModel.fromMap(Map<String, dynamic> map) {
    final raw = map['embedding'];
    return OpenAIEmbeddingsDataModel(
      embeddings: raw is List
          ? List<double>.from(
              raw.map((e) => e is double ? e : (e as num).toDouble()),
            )
          : const [],
      embeddingBase64: raw is String ? raw : null,
      index: map['index'] is int ? map['index'] as int : 0,
    );
  }

  @override
  bool operator ==(covariant OpenAIEmbeddingsDataModel other) {
    if (identical(this, other)) return true;
    final listEquals = const DeepCollectionEquality().equals;

    return listEquals(other.embeddings, embeddings) &&
        other.index == index &&
        other.embeddingBase64 == embeddingBase64;
  }

  @override
  String toString() =>
      'OpenAIEmbeddingsDataModel(embeddings: $embeddings, index: $index, embeddingBase64: $embeddingBase64)';
}
