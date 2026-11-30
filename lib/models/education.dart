import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    required this.title,
    required this.institution,
    required this.major,
    required this.description,
    required this.startYear,
    this.id,
    this.thumbnail = '',
    this.endYear,
    this.createdAt,
    this.updatedAt,
    this.starCount = 0,
    this.isStarred = false,
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;

  final String title;
  final String institution;
  final String major;
  final String description;

  @JsonKey(defaultValue: '')
  final String thumbnail;

  final int startYear;
  final int? endYear;

  @JsonKey(includeToJson: false)
  final DateTime? createdAt;

  @JsonKey(includeToJson: false)
  final DateTime? updatedAt;

  @JsonKey(defaultValue: 0, includeToJson: false)
  final int starCount;

  @JsonKey(defaultValue: false, includeToJson: false)
  final bool isStarred;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
