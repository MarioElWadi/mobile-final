import 'package:hive/hive.dart';

part 'category.g.dart';

@HiveType(typeId: 2)
class CategoryModel {
  @HiveField(0)
  String name;

  @HiveField(1)
  bool isExpense;

  CategoryModel({
    required this.name,
    required this.isExpense,
  });
}
