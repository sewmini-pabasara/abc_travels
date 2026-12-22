import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../core/validators.dart';
import '../../models/expense.dart';
import '../../viewmodels/trip_view_model.dart';
import '../../widgets/common_widgets.dart';

/// Travel budget tracker: set a budget, add expenses, see what is left.
class BudgetScreen extends StatefulWidget {
  final String tripId;
  const BudgetScreen({super.key, required this.tripId});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  late final Stream<List<Expense>> _expenses;

  @override
  void initState() {
    super.initState();
    _expenses = context.read<TripViewModel>().watchExpenses(widget.tripId);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TripViewModel>();
    final trip = vm.byId(widget.tripId);

    if (trip == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.error_outline,
          title: 'Trip not found',
          message: 'It may have been deleted.',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Budget & expenses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addExpense(context),
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
      body: StreamBuilder<List<Expense>>(
        stream: _expenses,
        builder: (context, snap) {
          if (snap.hasError) {
            return const EmptyState(
              icon: Icons.error_outline,
              title: 'Could not load expenses',
              message: 'Please try again.',
            );
          }
          final expenses = snap.data ?? const <Expense>[];
          final spent = expenses.fold<double>(0, (s, e) => s + e.amount);
          final remaining = trip.budget - spent;
          final progress = trip.budget <= 0
              ? 0.0
              : (spent / trip.budget).clamp(0.0, 1.0).toDouble();

          // Totals per category.
          final byCategory = <String, double>{};
          for (final e in expenses) {
            byCategory[e.category] = (byCategory[e.category] ?? 0) + e.amount;
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Text('Trip budget',
                            style: Theme.of(context).textTheme.titleMedium),
                        const Spacer(),
                        TextButton.icon(
                          icon: const Icon(Icons.edit, size: 18),
                          label: const Text('Set'),
                          onPressed: () => _editBudget(context, trip.budget),
                        ),
                      ]),
                      Text(formatLkr(trip.budget),
                          style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                        color: remaining < 0 ? Colors.red : null,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Spent: ${formatLkr(spent)}'),
                          Text(
                            remaining < 0
                                ? 'Over by ${formatLkr(-remaining)}'
                                : 'Left: ${formatLkr(remaining)}',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: remaining < 0 ? Colors.red : null),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (byCategory.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('By category',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Wrap(spacing: 8, children: [
                  for (final e in byCategory.entries)
                    Chip(
                      avatar: Icon(expenseIcon(e.key), size: 18),
                      label: Text('${e.key}: ${formatLkr(e.value)}'),
                    ),
                ]),
              ],
              const SizedBox(height: 12),
              Text('Expenses', style: Theme.of(context).textTheme.titleMedium),
              if (expenses.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: Center(child: Text('No expenses added yet.')),
                ),
              for (final e in expenses)
                Dismissible(
                  key: ValueKey(e.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    color: Colors.red,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => vm.deleteExpense(trip.id, e.id),
                  child: ListTile(
                    leading: CircleAvatar(child: Icon(expenseIcon(e.category))),
                    title: Text(e.title),
                    subtitle: Text('${e.category} | ${formatDate(e.date)}'),
                    trailing: Text(formatLkr(e.amount),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _editBudget(BuildContext context, double current) async {
    final vm = context.read<TripViewModel>();
    final trip = vm.byId(widget.tripId);
    if (trip == null) return;

    // The dialog owns (and disposes) its own TextEditingController, so the
    // controller lives until the closing animation has fully finished.
    final value = await showDialog<double>(
      context: context,
      builder: (_) => _BudgetDialog(current: current),
    );
    if (value != null) await vm.updateBudget(trip, value);
  }

  Future<void> _addExpense(BuildContext context) async {
    final vm = context.read<TripViewModel>();
    final expense = await showDialog<Expense>(
      context: context,
      builder: (_) => const _AddExpenseDialog(),
    );
    if (expense == null) return;
    try {
      await vm.addExpense(widget.tripId, expense);
    } catch (_) {
      if (context.mounted) showSnack(context, 'Could not save the expense');
    }
  }
}

// ---------------------------------------------------------------------------
// Dialogs
//
// Bug fix: previously the TextEditingControllers were created in the screen
// and disposed straight after `await showDialog(...)` returned. showDialog
// returns as soon as Navigator.pop is called, but the dialog is still on
// screen for its closing animation, so its TextFormFields were using
// controllers that had already been disposed. That caused the red error
// screen ("'_dependents.isEmpty': is not true").
//
// Each dialog is now a StatefulWidget that creates its controllers in its
// State and disposes them in dispose(), which Flutter calls only after the
// dialog has really been removed from the screen.
// ---------------------------------------------------------------------------

/// Dialog for setting the trip budget. Returns the amount, or null on cancel.
class _BudgetDialog extends StatefulWidget {
  final double current;
  const _BudgetDialog({required this.current});

  @override
  State<_BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<_BudgetDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount = TextEditingController(
    text: widget.current > 0 ? widget.current.toStringAsFixed(0) : '',
  );

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, double.parse(_amount.text.trim()));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Set budget (LKR)'),
    content: Form(
      key: _formKey,
      child: TextFormField(
        controller: _amount,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: 'Amount'),
        validator: Validators.amount,
        onFieldSubmitted: (_) => _save(),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _save, child: const Text('Save')),
    ],
  );
}

/// Dialog for adding an expense. Returns the new Expense, or null on cancel.
class _AddExpenseDialog extends StatefulWidget {
  const _AddExpenseDialog();

  @override
  State<_AddExpenseDialog> createState() => _AddExpenseDialogState();
}

class _AddExpenseDialogState extends State<_AddExpenseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  String _category = kExpenseCategories.first;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _add() {
    if (!_formKey.currentState!.validate()) return;
    // Hide the keyboard first so the dialog closes cleanly.
    FocusScope.of(context).unfocus();
    Navigator.pop(
      context,
      Expense(
        id: '',
        title: _title.text.trim(),
        category: _category,
        amount: double.parse(_amount.text.trim()),
        date: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add expense'),
    content: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'What for?'),
            validator: (v) => Validators.required(v, 'Description'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _amount,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Amount (LKR)'),
            validator: Validators.amount,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Category'),
            items: [
              for (final c in kExpenseCategories)
                DropdownMenuItem(value: c, child: Text(c)),
            ],
            onChanged: (v) => setState(() => _category = v ?? _category),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _add, child: const Text('Add')),
    ],
  );
}