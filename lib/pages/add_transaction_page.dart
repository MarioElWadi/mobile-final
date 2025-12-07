import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';
import '../widgets/add_category_dialog.dart';
import 'package:intl/intl.dart';

class AddTransactionPage extends StatefulWidget {
  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final titleCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  bool isExpense = true;
  DateTime selectedDate = DateTime.now();
  CategoryModel? selectedCategory;

  @override
  void initState() {
    super.initState();
    // Set default category after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final categoryProvider =
          Provider.of<CategoryProvider>(context, listen: false);
      if (categoryProvider.all.isNotEmpty) {
        setState(() {
          selectedCategory = categoryProvider.all[0];
        });
      }
    });
  }

  Future pickDate() async {
    DateTime? date = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDate: selectedDate,
    );
    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = Provider.of<CategoryProvider>(context);
    final categories = categoryProvider.all;

    return Scaffold(
      appBar: AppBar(title: const Text("Add Transaction")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amountCtrl,
              decoration: const InputDecoration(labelText: "Amount"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButton<CategoryModel>(
                    isExpanded: true,
                    value: selectedCategory,
                    hint: const Text("Select Category"),
                    items: categories.map((cat) {
                      return DropdownMenuItem(
                        value: cat,
                        child: Text(cat.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedCategory = val!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () async {
                    await showDialog(
                      context: context,
                      builder: (_) => AddCategoryDialog(),
                    );
                    // Refresh dropdown after adding new category
                    setState(() {});
                  },
                  icon: const Icon(Icons.add),
                  label: const Text("Add Category"),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Text("Type: "),
                Radio(
                  value: true,
                  groupValue: isExpense,
                  onChanged: (v) {
                    setState(() {
                      isExpense = true;
                    });
                  },
                ),
                const Text("Expense"),
                Radio(
                  value: false,
                  groupValue: isExpense,
                  onChanged: (v) {
                    setState(() {
                      isExpense = false;
                    });
                  },
                ),
                const Text("Income"),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text("Date: ${DateFormat('yyyy-MM-dd').format(selectedDate)}"),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: pickDate,
                  child: const Text("Pick Date"),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  if (selectedCategory == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please select a category")),
                    );
                    return;
                  }
                  if (titleCtrl.text.isEmpty || amountCtrl.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please fill all fields")),
                    );
                    return;
                  }
                  final t = TransactionModel(
                    title: titleCtrl.text,
                    amount: double.parse(amountCtrl.text),
                    category: selectedCategory!.name,
                    date: selectedDate,
                    isExpense: isExpense,
                  );
                  Provider.of<TransactionProvider>(context, listen: false)
                      .add(t);
                  Navigator.pop(context);
                },
                child: const Text("Save"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
