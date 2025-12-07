import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../widgets/transaction_tile.dart';

class DashboardPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);
    final transactions = provider.all;

    double income = 0;
    double expenses = 0;

    for (var t in transactions) {
      if (t.amount >= 0) {
        income += t.amount;
      } else {
        expenses += t.amount.abs();
      }
    }

    double balance = income - expenses;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Dashboard",
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            // Balance Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  const Text(
                    "Total Balance",
                    style: TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                  Text(
                    "\$${balance.toStringAsFixed(2)}",
                    style: const TextStyle(
                        fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text("Income",
                              style: TextStyle(color: Colors.green)),
                          Text("\$${income.toStringAsFixed(2)}"),
                        ],
                      ),
                      Column(
                        children: [
                          const Text("Expenses",
                              style: TextStyle(color: Colors.red)),
                          Text("\$${expenses.toStringAsFixed(2)}"),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Recent Transactions",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: transactions.isEmpty
                  ? const Center(
                      child: Text(
                        "No transactions yet.",
                        style: TextStyle(fontSize: 16, color: Colors.black54),
                      ),
                    )
                  : ListView.builder(
                      itemCount:
                          transactions.length > 5 ? 5 : transactions.length,
                      itemBuilder: (_, i) => TransactionTile(
                          transaction: transactions[i], index: i),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
