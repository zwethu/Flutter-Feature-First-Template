import 'package:equatable/equatable.dart';
import 'package:hive_ce/hive_ce.dart';

part 'feature_model.g.dart';

/// The data of this feature. Only data: no Firebase, no HTTP, no screen code.
///
/// After you copy this folder, rename `Feature` to your own name,
/// for example `ProductModel`.
///
/// All fields can be null, so missing data from the backend does not crash
/// the app.
///
/// Hive rules:
/// - Each model needs its own `typeId`. Two models can not use the same one.
/// - Never change or reuse a `HiveField` number after the app is released.
///   A new field gets the next number.
/// - After a change, run `dart run build_runner build`.
@HiveType(typeId: 0)
class FeatureModel extends Equatable {
  const FeatureModel({this.id, this.title, this.createdAt});

  @HiveField(0)
  final String? id;

  @HiveField(1)
  final String? title;

  @HiveField(2)
  final DateTime? createdAt;

  factory FeatureModel.fromJson(Map<String, dynamic> json) => FeatureModel(
        // toString, because some backends send the id as a number.
        id: json['id']?.toString(),
        title: json['title']?.toString(),
        createdAt: DateTime.tryParse('${json['createdAt']}'),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'createdAt': createdAt?.toUtc().toIso8601String(),
      };

  /// Makes a copy with some new values. The old one does not change.
  FeatureModel copyWith({String? id, String? title, DateTime? createdAt}) =>
      FeatureModel(
        id: id ?? this.id,
        title: title ?? this.title,
        createdAt: createdAt ?? this.createdAt,
      );

  /// Add every field here. Equatable uses it to compare two models.
  @override
  List<Object?> get props => [id, title, createdAt];

  @override
  String toString() =>
      'FeatureModel(id: $id, title: $title, createdAt: $createdAt)';
}
