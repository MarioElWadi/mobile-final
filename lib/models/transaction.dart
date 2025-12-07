import 'package:hive/hive.dart';

part 'transaction.g.dart';

@HiveType(typeId: 0)
class TransactionModel {
  @HiveField(0)
  String title;

  @HiveField(1)
  double amount;

  @HiveField(2)
  String category;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  bool isExpense; // NEW FIELD

  TransactionModel({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isExpense,
  });
}
