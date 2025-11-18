import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/settings_provider.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction.dart';

class AnalyticsScreen extends StatefulWidget {
  @override
  _AnalyticsScreenState createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String selectedTimeframe = 'Monthly';
  final List<String> timeframes = ['Monthly', 'Weekly', 'Yearly'];
  // Currency formatting comes from SettingsProvider

  @override
  Widget build(BuildContext context) {
    final txProvider = Provider.of<TransactionProvider>(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 30.0, bottom: 10),
            child: Text('Financial Analytics', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          ),
          // Timeframe Dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300)
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedTimeframe,
                isExpanded: true,
                items: timeframes.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value, style: TextStyle(color: Colors.purple.shade700, fontWeight: FontWeight.w600)),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    selectedTimeframe = newValue!;
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Summary Cards with Real Data
          Row(
            children: [
              _buildSummaryCard('Total Income', _getTotalIncome(txProvider), Colors.green),
              const SizedBox(width: 10),
              _buildSummaryCard('Total Expenses', _getTotalExpenses(txProvider), Colors.red),
            ],
          ),
          const SizedBox(height: 20),

          // Bar Chart with Real Data
          txProvider.transactions.isEmpty
              ? Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5)],
                  ),
                  height: 300,
                  child: Center(
                    child: Text(
                      'No transactions yet. Add transactions to see analytics.',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5)],
                  ),
                  height: 300,
                  child: BarChart(_buildBarChartData(txProvider)),
                ),
          const SizedBox(height: 20),

          // Detailed History
          const Text('Detailed History', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          if (txProvider.transactions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'No transactions to display',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: txProvider.transactions.length,
              itemBuilder: (context, index) {
                final tx = txProvider.transactions[index];
                final isExpense = tx.type == TransactionType.expense;
                final amountColor = isExpense ? Colors.red : Colors.green;
                final amountPrefix = isExpense ? '- ' : '+ ';

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: tx.category.color.withOpacity(0.1),
                        child: Icon(tx.category.icon, color: tx.category.color),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tx.category.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            Text(
                              DateFormat('MMM d, yyyy').format(tx.date),
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                            Text(
                        '$amountPrefix${Provider.of<SettingsProvider>(context).getCurrencyFormatter().format(tx.amount)}',
                        style: TextStyle(color: amountColor, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ],
                  ),
                );
              },
            ),
          const SizedBox(height: 50),
        ],
      ),
    );
  }

  // Calculate total income from real transactions
  double _getTotalIncome(TransactionProvider provider) {
    return provider.transactions
        .where((tx) => tx.type == TransactionType.income)
        .map((tx) => tx.amount)
        .fold(0.0, (sum, amount) => sum + amount);
  }

  // Calculate total expenses from real transactions
  double _getTotalExpenses(TransactionProvider provider) {
    return provider.transactions
        .where((tx) => tx.type == TransactionType.expense)
        .map((tx) => tx.amount)
        .fold(0.0, (sum, amount) => sum + amount);
  }

  // Build chart data based on real transactions and selected timeframe
  BarChartData _buildBarChartData(TransactionProvider provider) {
    final now = DateTime.now();
    
    // Get data based on selected timeframe
    List<double> incomeData = [];
    List<double> expenseData = [];
    List<String> labels = [];
    double maxY = 1000; // minimum maxY to avoid overflow

    if (selectedTimeframe == 'Monthly') {
      // Get last 6 months data
      for (int i = 5; i >= 0; i--) {
        final monthDate = DateTime(now.year, now.month - i, 1);
        final nextMonthDate = DateTime(now.year, now.month - i + 1, 1);

        double income = _getMonthlyIncome(provider, monthDate, nextMonthDate);
        double expense = _getMonthlyExpense(provider, monthDate, nextMonthDate);

        incomeData.add(income);
        expenseData.add(expense);
        labels.add(DateFormat('MMM').format(monthDate));

        maxY = maxY < income || maxY < expense ? (income > expense ? income : expense) : maxY;
      }
    } else if (selectedTimeframe == 'Weekly') {
      // Get last 4 weeks data
      for (int i = 3; i >= 0; i--) {
        final weekDate = DateTime(now.year, now.month, now.day - (7 * i));
        final nextWeekDate = DateTime(now.year, now.month, now.day - (7 * i) + 7);

        double income = _getWeeklyIncome(provider, weekDate, nextWeekDate);
        double expense = _getWeeklyExpense(provider, weekDate, nextWeekDate);

        incomeData.add(income);
        expenseData.add(expense);
        labels.add('W${4 - i}');

        maxY = maxY < income || maxY < expense ? (income > expense ? income : expense) : maxY;
      }
    } else if (selectedTimeframe == 'Yearly') {
      // Get last 5 years data
      for (int i = 4; i >= 0; i--) {
        final yearDate = DateTime(now.year - i, 1, 1);
        final nextYearDate = DateTime(now.year - i + 1, 1, 1);

        double income = _getYearlyIncome(provider, yearDate, nextYearDate);
        double expense = _getYearlyExpense(provider, yearDate, nextYearDate);

        incomeData.add(income);
        expenseData.add(expense);
        labels.add('${yearDate.year}');

        maxY = maxY < income || maxY < expense ? (income > expense ? income : expense) : maxY;
      }
    }

    // Round maxY to nearest 1000 for better visualization
    maxY = ((maxY / 1000).ceil() * 1000).toDouble();

    return BarChartData(
      alignment: BarChartAlignment.spaceAround,
      maxY: maxY,
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              if (value.toInt() < labels.length) {
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  child: Text(labels[value.toInt()], style: const TextStyle(fontSize: 12)),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (value, meta) {
              if (maxY >= 1000) {
                return Text('${(value / 1000).toStringAsFixed(0)}k', style: const TextStyle(fontSize: 10));
              } else {
                return Text('${value.toStringAsFixed(0)}', style: const TextStyle(fontSize: 10));
              }
            },
          ),
        ),
      ),
      gridData: const FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 1000),
      borderData: FlBorderData(show: false),
      barGroups: List.generate(
        incomeData.length,
        (index) => BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              toY: incomeData[index],
              color: Colors.blue.shade400,
              width: 10,
              borderRadius: BorderRadius.circular(4),
            ),
            BarChartRodData(
              toY: expenseData[index],
              color: Colors.red.shade400,
              width: 10,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      ),
    );
  }

  // Helper methods to calculate income/expense for different timeframes
  double _getMonthlyIncome(TransactionProvider provider, DateTime startDate, DateTime endDate) {
    return provider.transactions
        .where((tx) => tx.type == TransactionType.income && tx.date.isAfter(startDate) && tx.date.isBefore(endDate))
        .map((tx) => tx.amount)
        .fold(0.0, (sum, amount) => sum + amount);
  }

  double _getMonthlyExpense(TransactionProvider provider, DateTime startDate, DateTime endDate) {
    return provider.transactions
        .where((tx) => tx.type == TransactionType.expense && tx.date.isAfter(startDate) && tx.date.isBefore(endDate))
        .map((tx) => tx.amount)
        .fold(0.0, (sum, amount) => sum + amount);
  }

  double _getWeeklyIncome(TransactionProvider provider, DateTime startDate, DateTime endDate) {
    return provider.transactions
        .where((tx) => tx.type == TransactionType.income && tx.date.isAfter(startDate) && tx.date.isBefore(endDate))
        .map((tx) => tx.amount)
        .fold(0.0, (sum, amount) => sum + amount);
  }

  double _getWeeklyExpense(TransactionProvider provider, DateTime startDate, DateTime endDate) {
    return provider.transactions
        .where((tx) => tx.type == TransactionType.expense && tx.date.isAfter(startDate) && tx.date.isBefore(endDate))
        .map((tx) => tx.amount)
        .fold(0.0, (sum, amount) => sum + amount);
  }

  double _getYearlyIncome(TransactionProvider provider, DateTime startDate, DateTime endDate) {
    return provider.transactions
        .where((tx) => tx.type == TransactionType.income && tx.date.isAfter(startDate) && tx.date.isBefore(endDate))
        .map((tx) => tx.amount)
        .fold(0.0, (sum, amount) => sum + amount);
  }

  double _getYearlyExpense(TransactionProvider provider, DateTime startDate, DateTime endDate) {
    return provider.transactions
        .where((tx) => tx.type == TransactionType.expense && tx.date.isAfter(startDate) && tx.date.isBefore(endDate))
        .map((tx) => tx.amount)
        .fold(0.0, (sum, amount) => sum + amount);
  }

  Widget _buildSummaryCard(String title, double amount, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 5),
            Text(
              Provider.of<SettingsProvider>(context).getCurrencyFormatter().format(amount),
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }
}