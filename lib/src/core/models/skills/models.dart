/// Models for the /skills API.
library;

class OpenAISkillModel {
  final String id;
  final String? object;
  final String? name;
  final String? description;
  final int? createdAt;

  /// Kept for compatibility; spec field is [defaultVersion].
  final String? version;
  final String? defaultVersion;
  final String? latestVersion;

  OpenAISkillModel({
    required this.id,
    this.object,
    this.name,
    this.description,
    this.createdAt,
    this.version,
    this.defaultVersion,
    this.latestVersion,
  });

  factory OpenAISkillModel.fromMap(Map<String, dynamic> map) {
    return OpenAISkillModel(
      id: map['id'] as String? ?? '',
      object: map['object'] as String?,
      name: map['name'] as String?,
      description: map['description'] as String?,
      createdAt: map['created_at'] as int?,
      version: map['version']?.toString(),
      defaultVersion: map['default_version']?.toString(),
      latestVersion: map['latest_version']?.toString(),
    );
  }
}

class OpenAISkillVersionModel {
  final String? object;
  final String id;
  final String? skillId;
  final String? version;
  final int? createdAt;
  final String? name;
  final String? description;

  OpenAISkillVersionModel({
    required this.id,
    this.object,
    this.skillId,
    this.version,
    this.createdAt,
    this.name,
    this.description,
  });

  factory OpenAISkillVersionModel.fromMap(Map<String, dynamic> map) {
    return OpenAISkillVersionModel(
      object: map['object'] as String?,
      id: map['id'] as String? ?? '',
      skillId: map['skill_id'] as String?,
      version: map['version']?.toString(),
      createdAt: map['created_at'] as int?,
      name: map['name'] as String?,
      description: map['description'] as String?,
    );
  }
}

class OpenAISkillList {
  final List<OpenAISkillModel> data;
  final bool hasMore;

  OpenAISkillList({required this.data, required this.hasMore});

  factory OpenAISkillList.fromMap(Map<String, dynamic> map) {
    return OpenAISkillList(
      data: (map['data'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(OpenAISkillModel.fromMap)
          .toList(),
      hasMore: map['has_more'] as bool? ?? false,
    );
  }
}
