import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../widgets/transaction_list_item.dart';
import '../models/category.dart';
// intl not required here

class TransactionScreen extends StatelessWidget {
  void _openFilterSheet(BuildContext context) {
    final txProvider = Provider.of<TransactionProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
  builder: (BuildContext context) {
  String? selectedCategoryId = txProvider.currentFilterCategoryId;
        DateTime? start = null;
        DateTime? end = null;

        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Filter Transactions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    const Text('Category', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('All'),
                          selected: selectedCategoryId == null,
                          onSelected: (v) => setState(() => selectedCategoryId = null),
                        ),
                        ...mockCategories.map((c) => ChoiceChip(
                          label: Text(c.name),
                          selected: selectedCategoryId == c.id,
                          onSelected: (v) => setState(() => selectedCategoryId = v ? c.id : null),
                        )),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text('Date Range', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ElevatedButton(
                          child: const Text('All'),
                          onPressed: () {
                            setState(() { start = null; end = null; });
                          },
                        ),
                        ElevatedButton(
                          child: const Text('Today'),
                          onPressed: () {
                            final now = DateTime.now();
                            setState(() { start = DateTime(now.year, now.month, now.day); end = DateTime(now.year, now.month, now.day, 23, 59, 59); });
                          },
                        ),
                        ElevatedButton(
                          child: const Text('Last 7d'),
                          onPressed: () {
                            final now = DateTime.now();
                            setState(() { start = now.subtract(const Duration(days: 6)); end = DateTime(now.year, now.month, now.day, 23,59,59); });
                          },
                        ),
                        ElevatedButton(
                          child: const Text('Last 30d'),
                          onPressed: () {
                            final now = DateTime.now();
                            setState(() { start = now.subtract(const Duration(days: 29)); end = DateTime(now.year, now.month, now.day, 23,59,59); });
                          },
                        ),
                        ElevatedButton(
                          child: const Text('This Month'),
                          onPressed: () {
                            final now = DateTime.now();
                            setState(() { start = DateTime(now.year, now.month, 1); end = DateTime(now.year, now.month+1, 1).subtract(const Duration(seconds:1)); });
                          },
                        ),
                        ElevatedButton(
                          child: const Text('Custom'),
                          onPressed: () async {
                            final pickedStart = await showDatePicker(context: context, initialDate: DateTime.now().subtract(const Duration(days:7)), firstDate: DateTime(2000), lastDate: DateTime(2100));
                            if (pickedStart != null) {
                              final pickedEnd = await showDatePicker(context: context, initialDate: pickedStart.add(const Duration(days:1)), firstDate: pickedStart, lastDate: DateTime(2100));
                              if (pickedEnd != null) {
                                setState(() { start = DateTime(pickedStart.year, pickedStart.month, pickedStart.day); end = DateTime(pickedEnd.year, pickedEnd.month, pickedEnd.day, 23,59,59); });
                              }
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            txProvider.clearFilters();
                            Navigator.pop(context);
                          },
                          child: const Text('Clear'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            txProvider.setFilterCategory(selectedCategoryId);
                            txProvider.setFilterDateRange(start, end);
                            Navigator.pop(context);
                          },
                          child: const Text('Apply'),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
  final txProvider = Provider.of<TransactionProvider>(context);
  final filtered = txProvider.filteredTransactions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Transactions', style: TextStyle(fontWeight: FontWeight.bold)),
        // The CustomAppBar widget could replace this standard AppBar
        actions: [
          IconButton(
            onPressed: () => _openFilterSheet(context),
            icon: const Icon(Icons.filter_list),
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
        ],
      ),
      body: filtered.isEmpty
          ? const Center(
        child: Text('No transactions recorded yet!', style: TextStyle(fontSize: 18, color: Colors.grey)),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16.0).copyWith(top: 0),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final transaction = filtered[index];
          // Using the widget for consistency with edit and delete options
          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: TransactionListItem(
              transaction: transaction,
              onEdit: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Editing ${transaction.category.name} transaction'),
                    duration: const Duration(seconds: 2),
                    backgroundColor: Colors.blue,
                  ),
                );
              },
              onDelete: () {
                // Delete confirmation shown in modal
              },
            ),
          );
        },
      ),
    );
  }
}