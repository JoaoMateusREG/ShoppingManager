import 'package:hive/hive.dart';

part 'dependent_model.g.dart';

@HiveType(typeId: 1)
class DependentModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String? emoji; // avatar emoji

  @HiveField(3)
  late String color;

  @HiveField(4)
  late DateTime createdAt;

  DependentModel({
    required this.id,
    required this.name,
    this.emoji,
    required this.color,
    required this.createdAt,
  });
}
