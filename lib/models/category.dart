import 'package:flutter/material.dart';

class Category {
  final String id;
  final String name;
  final IconData icon;
  final Color color;

  Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color
  });
}

// Mock Categories List
final List<Category> mockCategories = [
  Category(id: 'c1', name: 'Groceries', icon: Icons.shopping_cart, color: Colors.green),
  Category(id: 'c2', name: 'Travel', icon: Icons.flight, color: Colors.blue),
  Category(id: 'c3', name: 'Car', icon: Icons.directions_car, color: Colors.red),
  Category(id: 'c4', name: 'Home', icon: Icons.home, color: Colors.brown),
  Category(id: 'c5', name: 'Insurance', icon: Icons.shield, color: Colors.orange),
  Category(id: 'c6', name: 'Education', icon: Icons.school, color: Colors.indigo),
  Category(id: 'c7', name: 'Marketing', icon: Icons.campaign, color: Colors.teal),
  Category(id: 'c8', name: 'Shopping', icon: Icons.shopping_bag, color: Colors.pink),
  Category(id: 'c9', name: 'Internet', icon: Icons.wifi, color: Colors.cyan),
  Category(id: 'c10', name: 'Water', icon: Icons.water_drop, color: Colors.lightBlue),
  Category(id: 'c11', name: 'Rent', icon: Icons.apartment, color: Colors.purple),
  Category(id: 'c12', name: 'Gym', icon: Icons.fitness_center, color: Colors.lime),
  Category(id: 'c13', name: 'Subscription', icon: Icons.subscriptions, color: Colors.deepOrange),
  Category(id: 'c14', name: 'Vacation', icon: Icons.beach_access, color: Colors.amber),
  Category(id: 'c15', name: 'Other', icon: Icons.more_horiz, color: Colors.grey),
];