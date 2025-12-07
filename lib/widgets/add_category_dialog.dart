import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';

class AddCategoryDialog extends StatefulWidget {
  @override
  _AddCategoryDialogState createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<AddCategoryDialog> {
  final TextEditingController _controller = TextEditingController();
  bool isExpense = true;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Add Category"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            decoration: InputDecoration(labelText: "Category Name"),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Type:"),
              DropdownButton<bool>(
                value: isExpense,
                items: const [
                  DropdownMenuItem(value: true, child: Text("Expense")),
                  DropdownMenuItem(value: false, child: Text("Income")),
                ],
                onChanged: (val) {
                  setState(() {
                    isExpense = val!;
                  });
                },
              )
            ],
          )
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("Cancel"),
        ),
        TextButton(
          onPressed: () {
            if (_controller.text.isNotEmpty) {
              Provider.of<CategoryProvider>(context, listen: false)
                  .addCategory(_controller.text, isExpense);
              Navigator.pop(context);
            }
          },
          child: Text("Add"),
        ),
      ],
    );
  }
}
