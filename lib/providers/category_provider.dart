import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/category.dart';

class CategoryProvider extends ChangeNotifier {
  final _box = Hive.box<CategoryModel>('categories');

  List<CategoryModel> get all => _box.values.toList();

  void addCategory(String name, bool isExpense) {
    _box.add(CategoryModel(name: name, isExpense: isExpense));
    notifyListeners();
  }
}
