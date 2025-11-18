import 'package:flutter/material.dart';
import '../models/category.dart';

class CategorySelectionScreen extends StatefulWidget {
  @override
  _CategorySelectionScreenState createState() => _CategorySelectionScreenState();
}

class _CategorySelectionScreenState extends State<CategorySelectionScreen> {
  List<Category> _filteredCategories = mockCategories;

  @override
  void initState() {
    super.initState();
    _filteredCategories = mockCategories;
  }

  void _filterCategories(String query) {
    setState(() {
      _filteredCategories = mockCategories.where((category) {
        final nameLower = category.name.toLowerCase();
        final queryLower = query.toLowerCase();
        return nameLower.contains(queryLower);
      }).toList();
    });
  }

  void _addCategory() {
    // Implement logic to add a new category (e.g., show a dialog)
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Add New Category functionality placeholder.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Category', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.grey.shade50,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0).copyWith(bottom: 8),
            child: TextField(
              onChanged: _filterCategories,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search categories...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey.shade200,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),

          // Add New Category Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TextButton.icon(
              onPressed: _addCategory,
              icon: Icon(Icons.add_circle_outline, color: Colors.purple.shade700),
              label: Text('Add New Category', style: TextStyle(color: Colors.purple.shade700)),
            ),
          ),

          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1.0,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: _filteredCategories.length,
              itemBuilder: (context, index) {
                final category = _filteredCategories[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop(category); // Return selected category
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5)],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 25,
                          backgroundColor: category.color.withOpacity(0.1),
                          child: Icon(category.icon, color: category.color, size: 28),
                        ),
                        const SizedBox(height: 8),
                        Flexible(child: Text(category.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12))),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}