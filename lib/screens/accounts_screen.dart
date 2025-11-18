import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/accounts_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/settings_provider.dart';
import '../models/account.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accountsProv = Provider.of<AccountsProvider>(context);
    final txProv = Provider.of<TransactionProvider>(context);
    final formatter = Provider.of<SettingsProvider>(context).getCurrencyFormatter();

    return Scaffold(
      appBar: AppBar(title: const Text('Accounts & Payment Modes')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ListView.separated(
              shrinkWrap: true,
              itemCount: accountsProv.accounts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, idx) {
                final acc = accountsProv.accounts[idx];
                final balance = accountsProv.balanceFor(acc.id, txProv.transactions);
                final active = accountsProv.activeAccount?.id == acc.id;
                return ListTile(
                  tileColor: active ? Colors.purple.shade50 : Colors.white,
                  leading: CircleAvatar(backgroundColor: acc.color, child: Text(acc.name[0])),
                  title: Text(acc.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(acc.type.toUpperCase()),
                  trailing: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(formatter.format(balance), style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(active ? 'Active' : 'Tap to set active', style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
                    ],
                  ),
                  onTap: () => accountsProv.setActiveAccount(acc.id),
                );
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add Account'),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    final nameCtrl = TextEditingController();
                    String type = 'cash';
                    return AlertDialog(
                      title: const Text('Create Account'),
                      content: Column(mainAxisSize: MainAxisSize.min, children: [
                        TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: type,
                          items: const [
                            DropdownMenuItem(value: 'cash', child: Text('Cash')),
                            DropdownMenuItem(value: 'card', child: Text('Card')),
                            DropdownMenuItem(value: 'bank', child: Text('Bank')),
                            DropdownMenuItem(value: 'upi', child: Text('UPI')),
                          ],
                          onChanged: (v) { if (v != null) type = v; },
                        ),
                      ]),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                        ElevatedButton(
                          onPressed: () {
                            final name = nameCtrl.text.trim();
                            if (name.isNotEmpty) {
                              final newAcc = Account(name: name, type: type, currency: 'INR');
                              accountsProv.addAccount(newAcc);
                              Navigator.pop(context);
                            }
                          },
                          child: const Text('Create'),
                        ),
                      ],
                    );
                  },
                );
              },
            )
          ],
        ),
      ),
    );
  }
}
