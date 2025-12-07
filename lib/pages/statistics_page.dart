import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../widgets/pie_chart_widget.dart';

class StatisticsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final data = Provider.of<TransactionProvider>(context).categoryTotals;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const Text(
              "Statistics",
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: data.isEmpty
                  ? const Center(
                      child: Text(
                        "No data yet.",
                        style: TextStyle(fontSize: 18, color: Colors.black54),
                      ),
                    )
                  : PieChartWidget(),
            ),
          ],
        ),
      ),
    );
  }
}
