import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
// import 'package:intl/intl.dart';
import '../providers/settings_provider.dart';
import '../widgets/transaction_list_item.dart'; // Use the dedicated widget

class HomeScreen extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    final txProvider = Provider.of<TransactionProvider>(context);
    final formatter = Provider.of<SettingsProvider>(context).getCurrencyFormatter();
    final currentSpending = txProvider.currentMonthExpense;
    final lastSpending = txProvider.lastMonthExpense;
    final walletBalance = txProvider.walletBalance;

    double percentChange = 0.0;
    if (lastSpending > 0) {
      percentChange = ((currentSpending - lastSpending) / lastSpending) * 100;
    }
    final isIncrease = percentChange > 0;
    final changeColor = isIncrease ? Colors.red.shade400 : Colors.green.shade400;

    return SingleChildScrollView(
      child: Column(
        children: [
          // Header with Purple Gradient
          Container(
            padding: const EdgeInsets.all(24.0).copyWith(bottom: 40, top: 50),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.deepPurple.shade400, Colors.purple.shade700],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Welcome Back', style: TextStyle(color: Colors.white70, fontSize: 16)),
                    Row(
                      children: [
                        // Placeholder for CustomAppBar icons/widgets
                        IconButton(icon: Icon(Icons.notifications_outlined, color: Colors.white), onPressed: () {}),
                        IconButton(icon: Icon(Icons.settings_outlined, color: Colors.white), onPressed: () {}),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Current Month Spending Summary
                const Text('Current Month Spending', style: TextStyle(color: Colors.white70, fontSize: 18)),
                Row(
                  children: [
                    Text(formatter.format(currentSpending), style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 10),
                    Icon(isIncrease ? Icons.arrow_upward : Icons.arrow_downward, color: changeColor, size: 20),
                    Text('${percentChange.abs().toStringAsFixed(1)}%', style: TextStyle(color: changeColor, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 30),
                // Wallet Balance Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Wallet Balance', style: TextStyle(color: Colors.white70, fontSize: 16)),
                      Text(formatter.format(walletBalance), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Recent Transactions Section
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Recent Transactions', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    TextButton(onPressed: () {}, child: Text('View All', style: TextStyle(color: Colors.purple.shade700))),
                  ],
                ),
                const SizedBox(height: 10),
                // Transaction List using the dedicated widget
                ...txProvider.transactions.take(5).map((tx) => TransactionListItem(transaction: tx)).toList(),
                const SizedBox(height: 50),
              ],
            ),
          ),
        ],
      ),
    );
  }
}