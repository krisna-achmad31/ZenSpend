import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:heroicons/heroicons.dart';
import '../../data/models/transaction_model.dart';
import '../../core/theme.dart';
import '../providers/transaction_provider.dart';
import '../providers/settings_provider.dart';

class AddTransactionScreen extends StatefulWidget {
  final TransactionModel? transaction;

  const AddTransactionScreen({super.key, this.transaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  bool _isIncome = false;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      _amountController.text = widget.transaction!.amount.toString();
      _descriptionController.text = widget.transaction!.description;
      _categoryController.text = widget.transaction!.category;
      _isIncome = widget.transaction!.isIncome;
      _selectedDate = widget.transaction!.date;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final currency = context.read<SettingsProvider>().settings.currencyCode;
      
      if (widget.transaction != null) {
        // Update existing transaction
        final updatedTx = TransactionModel(
          id: widget.transaction!.id,
          amount: double.parse(_amountController.text),
          isIncome: _isIncome,
          category: _categoryController.text,
          description: _descriptionController.text,
          date: _selectedDate,
          currency: currency,
        );
        context.read<TransactionProvider>().updateTransaction(updatedTx);
      } else {
        // Add new transaction
        context.read<TransactionProvider>().addTransaction(
          amount: double.parse(_amountController.text),
          isIncome: _isIncome,
          category: _categoryController.text,
          description: _descriptionController.text,
          date: _selectedDate,
          currency: currency,
        );
      }
      
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.transaction != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Transaction' : 'Add Transaction'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Material(
            type: MaterialType.transparency,
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<bool>(
                              title: const Text('Expense'),
                              value: false,
                              groupValue: _isIncome,
                              activeColor: AppTheme.errorColor,
                              onChanged: (value) => setState(() => _isIncome = value!),
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<bool>(
                              title: const Text('Income'),
                              value: true,
                              groupValue: _isIncome,
                              activeColor: AppTheme.accentColor,
                              onChanged: (value) => setState(() => _isIncome = value!),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _amountController,
                        decoration: const InputDecoration(
                          labelText: 'Amount',
                          prefixIcon: HeroIcon(HeroIcons.currencyDollar),
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Enter amount';
                          if (double.tryParse(value) == null) return 'Enter valid number';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _categoryController,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          prefixIcon: HeroIcon(HeroIcons.tag),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => value!.isEmpty ? 'Enter category' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          prefixIcon: HeroIcon(HeroIcons.clipboardDocumentList),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => value!.isEmpty ? 'Enter description' : null,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(isEditing ? 'Update Transaction' : 'Save Transaction', style: const TextStyle(color: Colors.white, fontSize: 16)),
                      )
                    ],
                  ),
                ),
            ),
          ),
        ),
      ),
    );
  }
}
