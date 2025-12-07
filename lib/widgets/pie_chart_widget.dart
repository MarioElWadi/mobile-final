import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';

class PieChartWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final data =
        Provider.of<TransactionProvider>(context).expenseCategoryTotals;
    if (data.isEmpty) {
      return SizedBox(
        height: 200,
        child: Center(child: Text('No expense data yet')),
      );
    }

    final sections = <PieChartSectionData>[];
    final keys = data.keys.toList();
    for (int i = 0; i < keys.length; i++) {
      final key = keys[i];
      final value = data[key]!;
      sections.add(PieChartSectionData(
        value: value,
        title: key,
        radius: 60,
        showTitle: true,
      ));
    }

    return SizedBox(
      height: 220,
      child: PieChart(PieChartData(sections: sections)),
    );
  }
}
