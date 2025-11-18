import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import 'category_selection_screen.dart';
import 'package:intl/intl.dart';

class TransactionFormScreen extends StatefulWidget {
  @override
  _TransactionFormScreenState createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  TransactionType _type = TransactionType.expense;
  Category? _selectedCategory;
  DateTime _selectedDate = DateTime.now();

  void _presentDatePicker() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  void _selectCategory() async {
    final Category? category = await Navigator.of(context).push(
      MaterialPageRoute(builder: (ctx) => CategorySelectionScreen()),
    );

    if (category != null) {
      setState(() {
        _selectedCategory = category;
      });
    }
  }

  void _submitData() {
    final enteredAmount = double.tryParse(_amountController.text);
    if (enteredAmount == null || enteredAmount <= 0 || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount and select a category.')),
      );
      return;
    }

    final newTx = Transaction(
      amount: enteredAmount,
      date: _selectedDate,
      category: _selectedCategory!,
      description: _descController.text,
      type: _type,
    );

    Provider.of<TransactionProvider>(context, listen: false).addTransaction(newTx);
    Navigator.of(context).pop(); // Close the modal
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 40),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Add New Transaction', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),

                // Transaction Type Toggle
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ChoiceChip(
                      label: Text('Expense', style: TextStyle(color: _type == TransactionType.expense ? Colors.white : Colors.red.shade400)),
                      selected: _type == TransactionType.expense,
                      selectedColor: Colors.red.shade400,
                      onSelected: (selected) => setState(() => _type = TransactionType.expense),
                    ),
                    const SizedBox(width: 10),
                    ChoiceChip(
                      label: Text('Income', style: TextStyle(color: _type == TransactionType.income ? Colors.white : Colors.green.shade400)),
                      selected: _type == TransactionType.income,
                      selectedColor: Colors.green.shade400,
                      onSelected: (selected) => setState(() => _type = TransactionType.income),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Amount Input
                TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Amount (\$) *',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 10),

                // Description Input
                TextField(
                  controller: _descController,
                  decoration: InputDecoration(
                    labelText: 'Description (Optional)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 10),

                // Category Selection
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: _selectedCategory?.color.withOpacity(0.1) ?? Colors.grey.shade100,
                    child: Icon(_selectedCategory?.icon ?? Icons.category, color: _selectedCategory?.color ?? Colors.grey),
                  ),
                  title: Text(_selectedCategory?.name ?? 'Select Category *', style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: _selectCategory,
                ),

                // Date Picker
                Row(
                  children: [
                    Expanded(
                      child: Text('Date: ${DateFormat('MMM d, yyyy').format(_selectedDate)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    TextButton.icon(
                      onPressed: _presentDatePicker,
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: const Text('Change Date'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Submit Button
                ElevatedButton(
                  onPressed: _submitData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple.shade600,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Save Transaction', style: TextStyle(color: Colors.white, fontSize: 18)),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}