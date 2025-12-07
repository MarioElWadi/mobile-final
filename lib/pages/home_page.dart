import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/pie_chart_widget.dart';
import 'transaction_form_page.dart';
import 'package:csv/csv.dart';
import 'package:universal_html/html.dart' as html;
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0; // 0 = Transactions, 1 = Statistics

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Finance Manager'),
        centerTitle: true,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Export Transactions as CSV',
            onPressed: () => exportTransactionsAsCSV(provider),
          )
        ],
      ),
      body: _currentIndex == 0
          ? _transactionsView(provider)
          : _statisticsView(provider),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (v) => setState(() => _currentIndex = v),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.list), label: 'Transactions'),
          BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart), label: 'Statistics'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TransactionFormPage(),
            )),
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _transactionsView(TransactionProvider provider) {
    final items = provider.all;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          color: Colors.indigo.shade50,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Balance', style: TextStyle(color: Colors.grey[700])),
                const SizedBox(height: 6),
                Text(
                  '\$${(provider.totalIncome - provider.totalExpense).toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ]),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('Income', style: TextStyle(color: Colors.green[700])),
                const SizedBox(height: 6),
                Text('\$${provider.totalIncome.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('Expense', style: TextStyle(color: Colors.red[700])),
                const SizedBox(height: 6),
                Text('\$${provider.totalExpense.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: items.isEmpty
              ? const Center(
                  child: Text('No transactions yet. Tap + to add one.'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    return TransactionTile(transaction: items[i], index: i);
                  },
                ),
        ),
      ],
    );
  }

  Widget _statisticsView(TransactionProvider provider) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 16),
          PieChartWidget(),
          const SizedBox(height: 16),
          ListTile(
            title: const Text('Total Income'),
            trailing: Text('\$${provider.totalIncome.toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.green)),
          ),
          ListTile(
            title: const Text('Total Expense'),
            trailing: Text('\$${provider.totalExpense.toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.red)),
          ),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Text('Expense by Category',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),
          ...provider.expenseCategoryTotals.entries.map((e) => ListTile(
                title: Text(e.key),
                trailing: Text('\$${e.value.toStringAsFixed(2)}'),
              )),
        ],
      ),
    );
  }

  // ---------------- CSV Export ----------------
  void exportTransactionsAsCSV(TransactionProvider provider) {
    final transactions = provider.all;

    if (transactions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No transactions to export")),
      );
      return;
    }

    // CSV header
    List<List<String>> rows = [
      ["Title", "Amount", "Category", "Date", "Type"]
    ];

    // Add rows
    for (var t in transactions) {
      rows.add([
        t.title,
        t.amount.toStringAsFixed(2),
        t.category,
        DateFormat('yyyy-MM-dd').format(t.date),
        t.isExpense ? "Expense" : "Income",
      ]);
    }

    // Convert to CSV string
    String csvData = const ListToCsvConverter().convert(rows);

    // Web download
    final bytes = html.Blob([csvData], 'text/csv');
    final url = html.Url.createObjectUrlFromBlob(bytes);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute("download", "transactions.csv")
      ..click();
    html.Url.revokeObjectUrl(url);
  }
}
