/// Models for custom audio voices (`/audio/voices`).
library;

class OpenAIVoiceModel {
  final String? object;
  final String id;

  /// How the voice was created: `prompt` or `audio_sample`.
  final String? type;
  final String? prompt;
  final String? name;
  final int? createdAt;

  OpenAIVoiceModel({
    required this.id,
    this.object,
    this.type,
    this.prompt,
    this.name,
    this.createdAt,
  });

  factory OpenAIVoiceModel.fromMap(Map<String, dynamic> map) {
    return OpenAIVoiceModel(
      object: map['object'] as String?,
      id: map['id'] as String? ?? '',
      type: map['type'] as String?,
      prompt: map['prompt'] as String?,
      name: map['name'] as String?,
      createdAt: map['created_at'] as int?,
    );
  }
}
