import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'analytics_screen.dart';
import 'transaction_form_screen.dart';
import 'transaction_screen.dart'; // List view placeholder
import 'account_screen.dart'; // Account view placeholder
import 'scan_receipt_screen.dart';
import '../widgets/add_transaction_modal.dart';

class MainAppShell extends StatefulWidget {
  const MainAppShell({super.key});

  @override
  State<MainAppShell> createState() => _MainAppShellState();
}

class _MainAppShellState extends State<MainAppShell> {
  int _selectedIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(),
      TransactionScreen(),
      AnalyticsScreen(),
      AccountScreen(
        onNavigateToTab: _onItemTapped,
        onOpenAddTransaction: _openAddTransactionModal,
      ),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _openAddTransactionModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddTransactionModal(
        onAddManually: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => TransactionFormScreen(),
          );
        },
        onScanReceipt: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ScanReceiptScreen()));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Home', 'Transactions', 'Analytics', 'Account'];
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_selectedIndex]),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () { Navigator.pushNamed(context, '/accounts'); }),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: Colors.deepPurple.shade400),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    CircleAvatar(radius: 28, backgroundColor: Colors.white, child: Icon(Icons.person, color: Colors.deepPurple, size: 32)),
                    SizedBox(height: 12),
                    Text('Personal Finance', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('Manage your money', style: TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.home),
                title: const Text('Home'),
                onTap: () { _onItemTapped(0); Navigator.pop(context); },
              ),
              ListTile(
                leading: const Icon(Icons.list_alt),
                title: const Text('Transactions'),
                onTap: () { _onItemTapped(1); Navigator.pop(context); },
              ),
              ListTile(
                leading: const Icon(Icons.analytics),
                title: const Text('Analytics'),
                onTap: () { _onItemTapped(2); Navigator.pop(context); },
              ),
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Account'),
                onTap: () { _onItemTapped(3); Navigator.pop(context); },
              ),
              const Divider(),
              // Accounts & Payment Modes removed
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Sign Out'),
                onTap: () { Navigator.pop(context); Navigator.pushReplacementNamed(context, '/login'); },
              ),
            ],
          ),
        ),
      ),
      body: _screens[_selectedIndex],
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddTransactionModal,
        backgroundColor: Colors.purple.shade600,
        child: const Icon(Icons.add, color: Colors.white, size: 30),
        elevation: 4,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  // Bottom navigation removed — navigation can be performed via other UI elements or routes.

}