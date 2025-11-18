import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/auth_provider.dart';
import 'package:intl/intl.dart';

class AccountScreen extends StatefulWidget {
  final Function(int)? onNavigateToTab;
  final VoidCallback? onOpenAddTransaction;

  const AccountScreen({
    super.key,
    this.onNavigateToTab,
    this.onOpenAddTransaction,
  });

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final NumberFormat currencyFormat =
      NumberFormat.currency(locale: 'en_US', symbol: '\$');

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final txProvider = Provider.of<TransactionProvider>(context);
    final walletBalance = txProvider.walletBalance;
    final totalTransactions = txProvider.transactions.length;
    final currentMonthExpense = txProvider.currentMonthExpense;

    return DefaultTabController(
      length: 2,
      child: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 180,
            floating: true,
            pinned: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.deepPurple.shade400,
                      Colors.purple.shade700
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 45,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person,
                          size: 50, color: Colors.purple.shade700),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'User Profile',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Personal Finance Tracker v1.0.0',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    // Sign out in profile header (visible when user logged in)
                    Consumer<AuthProvider>(
                      builder: (context, auth, _) {
                        if (auth.currentUser == null) return const SizedBox.shrink();
                        return SizedBox(
                          height: 36,
                          child: TextButton.icon(
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.purple.shade700,
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            icon: Icon(Icons.logout, size: 18, color: Colors.purple.shade700),
                            label: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.w600)),
                            onPressed: () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Sign Out'),
                                  content: const Text('Are you sure you want to sign out?'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
                                    TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Sign Out', style: TextStyle(color: Colors.red))),
                                  ],
                                ),
                              );
                              if (confirmed ?? false) {
                                auth.logout();
                                if (mounted) {
                                  Navigator.of(context).pushReplacementNamed('/login');
                                }
                              }
                            },
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    indicatorPadding: const EdgeInsets.all(4),
                    labelColor: Colors.purple.shade700,
                    unselectedLabelColor: Colors.white70,
                    labelStyle: const TextStyle(fontWeight: FontWeight.w700),
                    tabs: [
                      Tab(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.home, size: 16),
                            SizedBox(width: 8),
                            Text('Overview'),
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.navigation, size: 16),
                            SizedBox(width: 8),
                            Text('Navigation'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildOverviewTab(
                walletBalance, currentMonthExpense, totalTransactions),
            _buildNavigationTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab(double walletBalance, double currentMonthExpense,
      int totalTransactions) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Account Details',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87)),
          const SizedBox(height: 16),
          _buildDetailCard(
              Icons.wallet,
              'Wallet Balance',
              currencyFormat.format(walletBalance),
              Colors.green.shade400),
          const SizedBox(height: 12),
          _buildDetailCard(
              Icons.trending_down,
              'This Month\'s Expense',
              currencyFormat.format(currentMonthExpense),
              Colors.orange.shade400),
          const SizedBox(height: 12),
          _buildDetailCard(Icons.receipt, 'Total Transactions',
              totalTransactions.toString(), Colors.blue.shade400),
          const SizedBox(height: 32),
          const Text('Quick Actions',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87)),
          const SizedBox(height: 16),
          _buildActionButton(
              Icons.home,
              'Dashboard',
              'View home screen',
              () {
                widget.onNavigateToTab?.call(0);
              }),
          const SizedBox(height: 12),
          _buildActionButton(
              Icons.receipt_long,
              'Transactions',
              'View all transactions',
              () {
                widget.onNavigateToTab?.call(1);
              }),
          const SizedBox(height: 12),
          _buildActionButton(
              Icons.analytics,
              'Analytics',
              'View analytics',
              () {
                widget.onNavigateToTab?.call(2);
              }),
          const SizedBox(height: 32),
          _buildSettingsSection(),
        ],
      ),
    );
  }

  Widget _buildNavigationTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Bottom Navigation'),
          const SizedBox(height: 12),
          _buildClickableNavItem(
            'Account',
            'Tab 4',
            'Profile and settings',
            Icons.person,
            Colors.teal,
            () => widget.onNavigateToTab?.call(3),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader('Additional Controls'),
          const SizedBox(height: 12),
          _buildClickableNavItem(
            'Settings',
            'Home Bar',
            'App settings & preferences',
            Icons.settings,
            Colors.grey,
            _showAppSettings,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
        Text(label,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                const SizedBox(height: 3),
                Text(value,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String title, String desc, VoidCallback onPress) {
    return InkWell(
      onTap: onPress,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.purple.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.purple.shade200, width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.purple.shade400,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 2),
                  Text(desc, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.purple.shade400, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) => Text(
    title,
    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
  );

  Widget _buildClickableNavItem(String title, String loc, String func, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
                  const SizedBox(height: 1),
                  Text(loc, style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontStyle: FontStyle.italic)),
                  const SizedBox(height: 2),
                  Text(func, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color, size: 14),
          ],
        ),
      ),
    );
  }

  void _showAppSettings() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('⚙️ App Settings & Preferences'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSettingOption('Dark Mode', 'Toggle dark/light theme', Icons.dark_mode, Colors.indigo, onTap: () {
                  Navigator.pop(context);
                  _showDarkModeSettings();
                }),
                const Divider(height: 20),
                _buildSettingOption('Currency', 'USD (\$) - Change currency settings', Icons.currency_exchange, Colors.green, onTap: () {
                  Navigator.pop(context);
                  _showCurrencySettings();
                }),
                const Divider(height: 20),
                _buildSettingOption('Notifications', 'Enable/disable push notifications', Icons.notifications, Colors.orange, onTap: () {
                  Navigator.pop(context);
                  _showNotificationSettings();
                }),
                const Divider(height: 20),
                _buildSettingOption('Data Export', 'Export transactions as CSV', Icons.download, Colors.blue, onTap: () {
                  Navigator.pop(context);
                  _showDataExportSettings();
                }),
                const Divider(height: 20),
                _buildSettingOption('About App', 'App version 1.0.0 - Build info', Icons.info, Colors.purple, onTap: () {
                  Navigator.pop(context);
                  _showAboutApp();
                }),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showDarkModeSettings() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('🌙 Dark Mode Settings'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.light_mode, color: Colors.amber),
                title: const Text('Light Mode'),
                subtitle: const Text('Use light theme'),
                trailing: const Icon(Icons.check, color: Colors.green),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Light Mode activated'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.dark_mode, color: Colors.indigo),
                title: const Text('Dark Mode'),
                subtitle: const Text('Use dark theme'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Dark Mode activated'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.brightness_auto, color: Colors.grey),
                title: const Text('System Default'),
                subtitle: const Text('Follow system settings'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ System Default activated'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showCurrencySettings() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('💱 Currency Settings'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Text('🇺🇸', style: TextStyle(fontSize: 20)),
                title: const Text('USD - US Dollar'),
                subtitle: const Text('Currency: \$'),
                trailing: const Icon(Icons.check, color: Colors.green),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Currency set to USD (\$)'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Text('🇪🇺', style: TextStyle(fontSize: 20)),
                title: const Text('EUR - Euro'),
                subtitle: const Text('Currency: €'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Currency set to EUR (€)'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Text('🇬🇧', style: TextStyle(fontSize: 20)),
                title: const Text('GBP - British Pound'),
                subtitle: const Text('Currency: £'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Currency set to GBP (£)'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Text('🇮🇳', style: TextStyle(fontSize: 20)),
                title: const Text('INR - Indian Rupee'),
                subtitle: const Text('Currency: ₹'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Currency set to INR (₹)'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showNotificationSettings() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('🔔 Notification Preferences'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.notifications_active, color: Colors.orange),
                title: const Text('All Notifications'),
                subtitle: const Text('Receive all app notifications'),
                trailing: const Icon(Icons.toggle_on, color: Colors.green),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ All notifications enabled'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.payment, color: Colors.blue),
                title: const Text('Transaction Alerts'),
                subtitle: const Text('Notify on new transactions'),
                trailing: const Icon(Icons.toggle_on, color: Colors.green),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Transaction alerts enabled'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.trending_up, color: Colors.red),
                title: const Text('Budget Alerts'),
                subtitle: const Text('Warn when approaching budget limit'),
                trailing: const Icon(Icons.toggle_on, color: Colors.green),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Budget alerts enabled'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.notifications_none, color: Colors.grey),
                title: const Text('Disable All'),
                subtitle: const Text('No notifications'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ All notifications disabled'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showDataExportSettings() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('📊 Data Export & Backup'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.download, color: Colors.blue),
                title: const Text('Export as CSV'),
                subtitle: const Text('Download all transactions as CSV file'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Exporting transactions as CSV...'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.table_chart, color: Colors.orange),
                title: const Text('Export as Excel'),
                subtitle: const Text('Download all transactions as Excel file'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Exporting transactions as Excel...'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.backup, color: Colors.green),
                title: const Text('Backup Data'),
                subtitle: const Text('Create a backup of your data'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Backup created successfully'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.restore, color: Colors.purple),
                title: const Text('Restore from Backup'),
                subtitle: const Text('Restore data from a backup file'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Restore process initiated'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showAboutApp() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('ℹ️ About Personal Finance Tracker'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              _buildAboutItem('App Name', 'Personal Finance Tracker', Icons.app_shortcut),
              const SizedBox(height: 12),
              _buildAboutItem('Version', '1.0.0', Icons.info),
              const SizedBox(height: 12),
              _buildAboutItem('Build Number', '001', Icons.build),
              const SizedBox(height: 12),
              _buildAboutItem('Release Date', 'November 11, 2025', Icons.calendar_today),
              const SizedBox(height: 12),
              _buildAboutItem('Developer', 'Your Company', Icons.person),
              const SizedBox(height: 12),
              _buildAboutItem('Framework', 'Flutter', Icons.flutter_dash),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Track your expenses efficiently and manage your finances with ease.',
                  style: TextStyle(fontSize: 12, color: Colors.black87),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Check for updates...'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: const Text('Check Updates'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAboutItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.blue, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
              Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingOption(
    String title,
    String description,
    IconData icon,
    Color color, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsSection() {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Settings',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              // Settings container; the Sign Out action has been moved to the profile header
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.palette),
                      title: const Text('Appearance'),
                      subtitle: const Text('Theme & color settings'),
                      onTap: () {
                        _showDarkModeSettings();
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.currency_exchange),
                      title: const Text('Currency'),
                      subtitle: const Text('Change default currency'),
                      onTap: () {
                        _showCurrencySettings();
                      },
                    ),
                    const Divider(height: 1),
                    // Sign Out in Settings (also available in profile header)
                    Consumer<AuthProvider>(
                      builder: (context, auth, _) {
                        if (auth.currentUser == null) return const SizedBox.shrink();
                        return ListTile(
                          leading: Icon(Icons.logout, color: Colors.red.shade600),
                          title: const Text('Sign Out'),
                          subtitle: const Text('Sign out of your account'),
                          trailing: Icon(Icons.chevron_right, color: Colors.grey.shade400),
                          onTap: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Sign Out'),
                                content: const Text('Are you sure you want to sign out?'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
                                  TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Sign Out', style: TextStyle(color: Colors.red))),
                                ],
                              ),
                            );
                            if (confirmed ?? false) {
                              auth.logout();
                              if (mounted) Navigator.of(context).pushReplacementNamed('/login');
                            }
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
