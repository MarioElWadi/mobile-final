import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import 'package:intl/intl.dart';

class TransactionFormPage extends StatefulWidget {
  final TransactionModel? initialTransaction;
  final int? initialIndex; // UI index for editing

  TransactionFormPage({this.initialTransaction, this.initialIndex, super.key});

  @override
  State<TransactionFormPage> createState() => _TransactionFormPageState();
}

class _TransactionFormPageState extends State<TransactionFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _amountCtrl;
  String _category = 'Food';
  DateTime _date = DateTime.now();
  bool _isExpense = true;

  final categories = ['Food', 'Travel', 'Shopping', 'Bills', 'Salary', 'Other'];

  @override
  void initState() {
    super.initState();
    final t = widget.initialTransaction;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _amountCtrl =
        TextEditingController(text: t != null ? t.amount.toString() : '');
    _category = t?.category ?? 'Food';
    _date = t?.date ?? DateTime.now();
    _isExpense = t?.isExpense ?? true;
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context, listen: false);
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.initialTransaction == null
              ? 'Add Transaction'
              : 'Edit Transaction')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter title' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountCtrl,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Amount'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Enter amount';
                  final n = double.tryParse(v);
                  if (n == null) return 'Enter valid number';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _category,
                items: categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v ?? _category),
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text('Date: ${DateFormat.yMMMd().format(_date)}'),
                  ),
                  TextButton(
                    onPressed: () async {
                      final pick = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (pick != null) setState(() => _date = pick);
                    },
                    child: const Text('Choose'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('Type:'),
                  const SizedBox(width: 12),
                  ChoiceChip(
                    label: const Text('Expense'),
                    selected: _isExpense,
                    onSelected: (s) => setState(() => _isExpense = true),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Income'),
                    selected: !_isExpense,
                    onSelected: (s) => setState(() => _isExpense = false),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  final newT = TransactionModel(
                    title: _titleCtrl.text.trim(),
                    amount: double.parse(_amountCtrl.text.trim()),
                    category: _category,
                    date: _date,
                    isExpense: _isExpense,
                  );
                  if (widget.initialTransaction == null) {
                    await provider.add(newT);
                  } else {
                    await provider.edit(widget.initialIndex!, newT);
                  }
                  Navigator.pop(context);
                },
                child: Text(widget.initialTransaction == null ? 'Add' : 'Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
