// lib/screens/wallet/wallet_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../providers/app_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../app_widgets.dart';
import '../../models/models.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});
  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  String _catFilter = 'All';
  final _search = TextEditingController();
  String _srch = '';
  String _chartType = 'category'; // category | daily

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final wallet = context.watch<WalletProvider>();
    final auth = context.read<AuthProvider>();
    final pct = wallet.budget > 0
        ? (wallet.totalSpent / wallet.budget).clamp(0.0, 1.0)
        : 0.0;

    final filtered = wallet.expenses.where((e) {
      if (_catFilter != 'All' &&
          e.category != _catFilter.toLowerCase().split(' ')[0]) return false;
      if (_srch.isNotEmpty &&
          !e.title.toLowerCase().contains(_srch.toLowerCase())) return false;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        title: const Text('Travel Wallet'),
        leading: IconButton(
            icon: const Icon(Icons.chevron_left, color: AppColors.accent),
            onPressed: () => Navigator.pop(context)),
        actions: [
          TextButton(
              onPressed: () =>
                  _showBudgetSheet(context, auth.uid!, wallet.budget),
              child: const Text('💰 Budget',
                  style: TextStyle(
                      color: AppColors.accent, fontWeight: FontWeight.w700))),
        ],
      ),
      floatingActionButton:
          GradientFAB(onPressed: () => _showForm(context, auth.uid!, null)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
        children: [
          // Budget Card
          AppCard(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                const Text('Trip Spending',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                const Text('Remaining',
                    style:
                        TextStyle(fontSize: 13, color: AppColors.text2Light)),
                Text(
                    '₹${_fmt(wallet.remaining.abs())}${wallet.remaining < 0 ? ' over' : ''}',
                    style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: wallet.remaining < 0
                            ? AppColors.red
                            : AppColors.accent)),
                const SizedBox(height: 10),
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Budget',
                                style: TextStyle(
                                    fontSize: 11, color: AppColors.text2Light)),
                            Text('₹${_fmt(wallet.budget)}',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: isDark
                                        ? AppColors.textDark
                                        : AppColors.textLight)),
                          ]),
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('Spent',
                                style: TextStyle(
                                    fontSize: 11, color: AppColors.text2Light)),
                            Text('₹${_fmt(wallet.totalSpent)}',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: isDark
                                        ? AppColors.textDark
                                        : AppColors.textLight)),
                          ]),
                    ]),
                const SizedBox(height: 10),
                ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                        value: pct,
                        minHeight: 7,
                        backgroundColor: isDark
                            ? const Color(0xFF3A3A3C)
                            : const Color(0xFFE5E5EA),
                        valueColor: AlwaysStoppedAnimation<Color>(
                            pct > 0.9 ? AppColors.red : AppColors.accent))),
              ])),
          const SizedBox(height: 12),

          // Charts
          if (wallet.expenses.isNotEmpty)
            AppCard(
                padding: const EdgeInsets.all(14),
                child: Column(children: [
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Analytics',
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? AppColors.textDark
                                    : AppColors.textLight)),
                        Row(children: [
                          for (final type in ['category', 'daily'])
                            Padding(
                                padding: const EdgeInsets.only(left: 6),
                                child: GestureDetector(
                                    onTap: () =>
                                        setState(() => _chartType = type),
                                    child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 130),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 5),
                                        decoration: BoxDecoration(
                                            color: _chartType == type
                                                ? AppColors.accent
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            border: _chartType == type
                                                ? null
                                                : Border.all(
                                                    color: isDark
                                                        ? AppColors.borderDark
                                                        : AppColors
                                                            .borderLight)),
                                        child: Text(
                                            type == 'category'
                                                ? 'Category'
                                                : 'Daily',
                                            style: TextStyle(
                                                color: _chartType == type
                                                    ? Colors.white
                                                    : AppColors.text2Light,
                                                fontSize: 12,
                                                fontWeight:
                                                    FontWeight.w600))))),
                        ]),
                      ]),
                  const SizedBox(height: 12),
                  if (_chartType == 'category')
                    _buildCategoryChart(wallet, isDark)
                  else
                    _buildDailyChart(wallet, isDark),
                ])),
          const SizedBox(height: 12),

          // Search + Filters
          AppSearchBar(
              controller: _search,
              placeholder: 'Search expenses...',
              onClear: () => setState(() => _srch = '')),
          const SizedBox(height: 6),
          FilterChipRow(
              options: [
                'All',
                ...ExpenseCategories.all
                    .map((c) => '${c['icon']} ${c['label']}')
              ],
              selected: _catFilter,
              onSelect: (v) => setState(() => _catFilter = v)),
          const SizedBox(height: 10),

          if (filtered.isEmpty)
            EmptyStateWidget(
                icon: '💰',
                title: 'No expenses yet',
                subtitle: 'Start tracking your trip spending.',
                ctaLabel: '+ Add Expense',
                onCta: () => _showForm(context, auth.uid!, null))
          else
            ...filtered.map((e) => _ExpenseCard(
                expense: e,
                isDark: isDark,
                onEdit: () => _showForm(context, auth.uid!, e),
                onDelete: () async {
                  final ok =
                      await showConfirmDialog(context, 'Delete this expense?');
                  if (ok == true)
                    context.read<WalletProvider>().deleteExpense(e.id);
                })),
        ],
      ),
    );
  }

  Widget _buildCategoryChart(WalletProvider wallet, bool isDark) {
    final totals = wallet.categoryTotals;
    if (totals.isEmpty) return const SizedBox();
    final maxVal = totals.values.reduce((a, b) => a > b ? a : b);
    return Column(
        children: totals.entries.map((entry) {
      final cat = ExpenseCategories.all.firstWhere((c) => c['id'] == entry.key,
          orElse: () => {'icon': '💸', 'label': entry.key});
      final pct = entry.value / wallet.totalSpent;
      return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('${cat['icon']} ${cat['label']}',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color:
                          isDark ? AppColors.textDark : AppColors.textLight)),
              Text('₹${_fmt(entry.value)} (${(pct * 100).round()}%)',
                  style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.accent,
                      fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 4),
            ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                    value: entry.value / maxVal,
                    minHeight: 6,
                    backgroundColor: isDark
                        ? const Color(0xFF3A3A3C)
                        : const Color(0xFFE5E5EA),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.accent))),
          ]));
    }).toList());
  }

  Widget _buildDailyChart(WalletProvider wallet, bool isDark) {
    final data = wallet.last7Days; // List<double>

    final maxVal = data.isEmpty ? 0 : data.reduce((a, b) => a > b ? a : b);
    if (maxVal == 0)
      return const Center(
          child: Text('No data for last 7 days',
              style: TextStyle(color: AppColors.text2Light)));
    return SizedBox(
        height: 100,
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: data.map((d) {
              final total = d;
              final pct = total / maxVal;
              return Expanded(
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                    if (total > 0)
                      Text(
                          '₹${total > 999 ? '${(total / 1000).round()}k' : total.toInt()}',
                          style: const TextStyle(
                              fontSize: 8,
                              color: AppColors.accent,
                              fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        height: (pct * 70).clamp(total > 0 ? 4.0 : 0.0, 70.0),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                            gradient: AppColors.accentGradient,
                            borderRadius: BorderRadius.circular(4))),
                    const SizedBox(height: 4),
                    Text('Day', style: const TextStyle(fontSize: 9)),
                  ]));
            }).toList()));
  }

  String _fmt(double v) =>
      v > 9999 ? '${(v / 1000).round()}k' : v.toInt().toString();

  void _showBudgetSheet(BuildContext context, String uid, double current) {
    final ctrl = TextEditingController(text: current.toInt().toString());
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (ctx) => Padding(
              padding:
                  EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
                decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : Colors.white,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(26))),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                      width: 38,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2))),
                  const Text('Set Budget',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 14),
                  FieldRow(
                      label: 'Total Trip Budget (₹)',
                      child: TextField(
                          controller: ctrl,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(hintText: 'e.g. 50000'))),
                  OrangeButton(
                      label: 'Save Budget',
                      fullWidth: true,
                      onPressed: () async {
                        final val = double.tryParse(ctrl.text);
                        if (val != null)
                          await context
                              .read<WalletProvider>()
                              .updateBudget(uid, val);
                        if (mounted) Navigator.pop(ctx);
                      }),
                ]),
              ),
            ));
  }

  void _showForm(BuildContext context, String uid, ExpenseModel? existing) {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (ctx) => _ExpenseForm(uid: uid, existing: existing));
  }
}

class _ExpenseCard extends StatelessWidget {
  final ExpenseModel expense;
  final bool isDark;
  final VoidCallback onEdit, onDelete;
  const _ExpenseCard(
      {required this.expense,
      required this.isDark,
      required this.onEdit,
      required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final cat = ExpenseCategories.all.firstWhere(
        (c) => c['id'] == expense.category,
        orElse: () => {'icon': '💸', 'label': expense.category});
    return Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: AppCard(
            child: Column(children: [
          Row(children: [
            IconBox(
                icon: cat['icon']!, bgColor: AppColors.accentLight, size: 44),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(expense.title,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.textDark
                              : AppColors.textLight)),
                  Text(
                      '📍 ${expense.location ?? '—'} · ${expense.date.toString().substring(0, 10)}',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.text2Light)),
                  if (expense.payMethod != null)
                    TagChip(
                        label: expense.payMethod!,
                        color: AppColors.text2Light,
                        bgColor: isDark ? AppColors.bgDark : AppColors.bgLight),
                ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('₹${expense.amount.toInt()}',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color:
                          isDark ? AppColors.textDark : AppColors.textLight)),
              TagChip(label: cat['label']!),
            ]),
          ]),
          const Divider(height: 14),
          Row(children: [
            Expanded(child: GhostButton(label: '✏️ Edit', onPressed: onEdit)),
            const SizedBox(width: 8),
            Expanded(
                child: DangerButton(label: '🗑️ Delete', onPressed: onDelete)),
          ]),
        ])));
  }
}

class _ExpenseForm extends StatefulWidget {
  final String uid;
  final ExpenseModel? existing;
  const _ExpenseForm({required this.uid, this.existing});
  @override
  State<_ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<_ExpenseForm> {
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  String _category = 'food';
  String? _payMethod;
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final e = widget.existing!;
      _titleCtrl.text = e.title;
      _amountCtrl.text = e.amount.toInt().toString();
      _locationCtrl.text = e.location ?? '';
      _category = e.category;
      _payMethod = e.payMethod;
      _date = e.date;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.88),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
        decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : Colors.white,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(26))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 38,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2))),
          Text(widget.existing != null ? 'Edit Expense' : 'Add Expense',
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          Expanded(
              child: SingleChildScrollView(
                  child: Column(children: [
            FieldRow(
                label: 'Title',
                child: TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                        hintText: 'e.g. Lunch in Manali'))),
            FieldRow(
                label: 'Amount (₹)',
                child: TextField(
                    controller: _amountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: '500'))),
            FieldRow(
                label: 'Category',
                child: SizedBox(
                    height: 34,
                    child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        separatorBuilder: (_, __) => const SizedBox(width: 6),
                        itemCount: ExpenseCategories.all.length,
                        itemBuilder: (ctx, i) {
                          final c = ExpenseCategories.all[i];
                          final active = _category == c['id'];
                          return GestureDetector(
                              onTap: () => setState(() => _category = c['id']!),
                              child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 130),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 7),
                                  decoration: BoxDecoration(
                                      color: active
                                          ? AppColors.accent
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(20),
                                      border: active
                                          ? null
                                          : Border.all(
                                              color: isDark
                                                  ? AppColors.borderDark
                                                  : AppColors.borderLight)),
                                  child: Text('${c['icon']} ${c['label']}',
                                      style: TextStyle(
                                          color: active
                                              ? Colors.white
                                              : AppColors.text2Light,
                                          fontWeight: active
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          fontSize: 13))));
                        }))),
            Row(children: [
              Expanded(
                  child: FieldRow(
                      label: 'Date',
                      child: GestureDetector(
                          onTap: () async {
                            final d = await showDatePicker(
                                context: context,
                                initialDate: _date,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2099));
                            if (d != null) setState(() => _date = d);
                          },
                          child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF2C2C2E)
                                      : AppColors.bgLight,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: isDark
                                          ? AppColors.borderDark
                                          : AppColors.borderLight)),
                              child: Text(
                                  '${_date.day}/${_date.month}/${_date.year}',
                                  style: TextStyle(
                                      color: isDark
                                          ? AppColors.textDark
                                          : AppColors.textLight)))))),
              const SizedBox(width: 10),
              Expanded(
                  child: FieldRow(
                      label: 'Location',
                      child: TextField(
                          controller: _locationCtrl,
                          decoration:
                              const InputDecoration(hintText: 'City')))),
            ]),
            FieldRow(
                label: 'Payment Method',
                child: SizedBox(
                    height: 34,
                    child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        separatorBuilder: (_, __) => const SizedBox(width: 6),
                        itemCount: ['Cash', 'Card', 'UPI', 'Other'].length,
                        itemBuilder: (ctx, i) {
                          final m = ['Cash', 'Card', 'UPI', 'Other'][i];
                          final active = _payMethod == m;
                          return GestureDetector(
                              onTap: () => setState(() => _payMethod = m),
                              child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 130),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 7),
                                  decoration: BoxDecoration(
                                      color: active
                                          ? AppColors.accent
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(20),
                                      border: active
                                          ? null
                                          : Border.all(
                                              color: isDark
                                                  ? AppColors.borderDark
                                                  : AppColors.borderLight)),
                                  child: Text(m,
                                      style: TextStyle(
                                          color: active
                                              ? Colors.white
                                              : AppColors.text2Light,
                                          fontWeight: active
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          fontSize: 13))));
                        }))),
            OrangeButton(
                label:
                    widget.existing != null ? 'Update Expense' : 'Save Expense',
                fullWidth: true,
                onPressed: () async {
                  final amount = double.tryParse(_amountCtrl.text);
                  if (_titleCtrl.text.isEmpty || amount == null) return;
                  final model = ExpenseModel(
                      id: widget.existing?.id ?? const Uuid().v4(),
                      userId: widget.uid,
                      title: _titleCtrl.text.trim(),
                      category: _category,
                      amount: amount,
                      location: _locationCtrl.text.isEmpty
                          ? null
                          : _locationCtrl.text.trim(),
                      payMethod: _payMethod,
                      date: _date,
                      createdAt: widget.existing?.createdAt ?? DateTime.now());
                  await context.read<WalletProvider>().saveExpense(model);
                  if (mounted) Navigator.pop(context);
                }),
          ]))),
        ]),
      ),
    );
  }
}
