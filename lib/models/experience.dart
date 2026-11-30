import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// An experience returned by the Django REST Framework API.
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    this.id,
    required this.title,
    required this.organization,
    this.orgLogo = '',
    this.location = '',
    required this.description,
    required this.startedAt,
    this.endedAt,
    this.skills = '',
    this.likedBy = const [],
    this.isOngoing,
    this.skillsList = const [],
    this.likeCounts = 0,
    this.likedByName = '',
    this.isLiked = false,
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  @JsonKey(includeToJson: false)
  final List<int> likedBy;
  @JsonKey(includeToJson: false)
  final bool? isOngoing;
  @JsonKey(includeToJson: false)
  final List<String> skillsList;
  @JsonKey(includeToJson: false)
  final int likeCounts;
  @JsonKey(includeToJson: false)
  final String likedByName;
  @JsonKey(includeToJson: false)
  final bool isLiked;

  final String title;
  final String organization;
  final String description;
  final String orgLogo;
  final String? location;
  final DateTime startedAt;
  final DateTime? endedAt;
  final String skills;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
