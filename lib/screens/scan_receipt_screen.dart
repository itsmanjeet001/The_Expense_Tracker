import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/ocr_service.dart';
import '../services/receipt_parser.dart';
import '../services/categoriser_service.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../providers/transaction_provider.dart';

class ScanReceiptScreen extends StatefulWidget {
  const ScanReceiptScreen({super.key});

  @override
  State<ScanReceiptScreen> createState() => _ScanReceiptScreenState();
}

class _ScanReceiptScreenState extends State<ScanReceiptScreen> {
  final OcrService _ocr = OcrService();
  final CategorizerService _categorizer = CategorizerService();
  File? _image;
  String _rawText = '';

  final _formKey = GlobalKey<FormState>();
  String _currency = 'INR';
  double? _amount;
  DateTime _date = DateTime.now();
  String? _merchant;
  Category? _category;
  double _categoryConfidence = 0.0;

  @override
  void dispose() {
    _ocr.dispose();
    super.dispose();
  }

  Future<void> _pickImage(bool fromCamera) async {
    final file = await _ocr.pickImage(fromCamera: fromCamera);
    if (file == null) return;
    setState(() {
      _image = file;
      _rawText = 'Extracting...';
    });
    final text = await _ocr.extractTextFromFile(file);
    final parsed = parseTransactionFromText(text);
    
    // Auto-suggest category based on merchant
    Category? suggestedCat;
    double confidence = 0.0;
    if (parsed?.merchant != null) {
      final (cat, conf) = _categorizer.suggestCategory(parsed!.merchant!, rawText: text);
      suggestedCat = cat;
      confidence = conf;
    }
    
    setState(() {
      _rawText = text;
      _amount = parsed?.amount;
      _date = parsed?.date ?? DateTime.now();
      _merchant = parsed?.merchant;
      _category = suggestedCat ?? parsed?.category ?? mockCategories.last;
      _categoryConfidence = confidence;
    });
  }

  void _save() {
    if (_amount == null) return;
    final tx = Transaction(
      amount: _amount!,
      date: _date,
      category: _category ?? mockCategories.last,
      description: _merchant ?? 'Scanned receipt',
      type: TransactionType.expense,
      currency: _currency,
      merchant: _merchant,
      scannedImagePath: _image?.path,
      parsedFromOCR: true,
    );
    Provider.of<TransactionProvider>(context, listen: false).addTransaction(tx);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Receipt'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () => _pickImage(true),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Camera'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => _pickImage(false),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Gallery'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_image != null)
              SizedBox(
                height: 160,
                child: Image.file(_image!),
              ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        initialValue: _amount?.toStringAsFixed(2) ?? '',
                        decoration: const InputDecoration(labelText: 'Amount'),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (v) => _amount = double.tryParse(v),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _date,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) setState(() => _date = picked);
                        },
                        child: AbsorbPointer(
                          child: TextFormField(
                            decoration: InputDecoration(labelText: 'Date'),
                            controller: TextEditingController(text: '${_date.year}-${_date.month}-${_date.day}'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: _merchant ?? '',
                        decoration: const InputDecoration(labelText: 'Merchant'),
                        onChanged: (v) => _merchant = v,
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<Category>(
                        value: _category ?? mockCategories.last,
                        items: mockCategories.map((c) => DropdownMenuItem(value: c, child: Text(c.name))).toList(),
                        onChanged: (v) => setState(() => _category = v),
                        decoration: InputDecoration(
                          labelText: 'Category',
                          helperText: _categoryConfidence > 0 ? 'Suggested (confidence: ${(_categoryConfidence * 100).toStringAsFixed(0)}%)' : null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _currency,
                        items: ['INR', 'USD', 'EUR'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                        onChanged: (v) => setState(() => _currency = v ?? 'INR'),
                        decoration: const InputDecoration(labelText: 'Currency'),
                      ),
                      const SizedBox(height: 12),
                      const Text('Raw OCR text', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(8),
                        color: Colors.grey.shade100,
                        child: Text(_rawText.isEmpty ? 'No text extracted yet' : _rawText),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                          const SizedBox(width: 8),
                          ElevatedButton(onPressed: _save, child: const Text('Save')),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
