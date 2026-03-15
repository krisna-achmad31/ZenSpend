import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:heroicons/heroicons.dart';
import '../../core/theme.dart';
import '../../core/services/pdf_service.dart';
import '../providers/transaction_provider.dart';
import '../providers/settings_provider.dart';
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'add_transaction_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ZenSpend Pro'),
        actions: [
          IconButton(
            icon: const HeroIcon(HeroIcons.documentArrowDown),
            onPressed: () async {
              final txProvider = Provider.of<TransactionProvider>(context, listen: false);
              final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
              
              if (txProvider.transactions.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No transactions to export')),
                );
                return;
              }

              final ByteData data = await rootBundle.load('assets/images/logo.png');
              final Uint8List logoBytes = data.buffer.asUint8List();

              await PdfService.generateAndPrintPdf(
                transactions: txProvider.transactions,
                totalIncome: txProvider.totalIncome,
                totalExpense: txProvider.totalExpense,
                netBalance: txProvider.netBalance,
                currencyCode: settingsProvider.settings.currencyCode,
                logoBytes: logoBytes,
              );
            },
          ),
          IconButton(
            icon: const HeroIcon(HeroIcons.cog6Tooth),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer2<TransactionProvider, SettingsProvider>(
        builder: (context, txProvider, settingsProvider, child) {
          final currencyFormatter = NumberFormat.simpleCurrency(
            name: settingsProvider.settings.currencyCode,
          );

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBalanceCard(context, txProvider, currencyFormatter),
                const SizedBox(height: 24),
                Text(
                  'Recent Transactions',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: txProvider.transactions.isEmpty
                      ? const Center(
                          child: Text(
                            'No transactions yet. Add one!',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: txProvider.transactions.length,
                          itemBuilder: (context, index) {
                            final tx = txProvider.transactions[index];
                            return _buildTransactionItem(
                              context,
                              tx,
                              currencyFormatter,
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab-add-transaction',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          );
        },
        child: const HeroIcon(HeroIcons.plus),
      ),
    );
  }

  Widget _buildBalanceCard(
      BuildContext context, TransactionProvider provider, NumberFormat formatter) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryColor, Color(0xFF3F51B5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Balance',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            formatter.format(provider.netBalance),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildIncomeExpenseColumn(
                'Income',
                formatter.format(provider.totalIncome),
                AppTheme.accentColor,
                HeroIcons.arrowDownLeft,
              ),
              _buildIncomeExpenseColumn(
                'Expense',
                formatter.format(provider.totalExpense),
                AppTheme.errorColor,
                HeroIcons.arrowUpRight,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIncomeExpenseColumn(
      String label, String amount, Color color, HeroIcons icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(8),
              ),
              child: HeroIcon(icon, size: 16, color: color),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          amount,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionItem(
      BuildContext context, dynamic tx, NumberFormat formatter) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    return Dismissible(
      key: Key(tx.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20.0),
        decoration: BoxDecoration(
          color: AppTheme.errorColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const HeroIcon(HeroIcons.trash, color: Colors.white),
      ),
      onDismissed: (direction) {
        context.read<TransactionProvider>().deleteTransaction(tx.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Transaction deleted'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                context.read<TransactionProvider>().addTransaction(
                  amount: tx.amount,
                  isIncome: tx.isIncome,
                  category: tx.category,
                  description: tx.description,
                  date: tx.date,
                  currency: tx.currency,
                );
              },
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddTransactionScreen(transaction: tx),
              ),
            );
          },
          leading: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: tx.isIncome
                  ? AppTheme.accentColor.withOpacity(0.1)
                  : AppTheme.errorColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: HeroIcon(
              tx.isIncome ? HeroIcons.arrowDownLeft : HeroIcons.arrowUpRight,
              color: tx.isIncome ? AppTheme.accentColor : AppTheme.errorColor,
            ),
          ),
          title: Text(
            tx.category,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            '${tx.description} • ${dateFormat.format(tx.date)}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Text(
            '${tx.isIncome ? '+' : '-'}${formatter.format(tx.amount)}',
            style: TextStyle(
              color: tx.isIncome ? AppTheme.accentColor : AppTheme.errorColor,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
