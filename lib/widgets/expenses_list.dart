import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kosher_dart/kosher_dart.dart';
import 'package:maaser_tracker/models/cash_flow.dart';
import 'package:maaser_tracker/models/transaction_type.dart';
import 'package:maaser_tracker/providers/cash_flow_provider.dart';
import 'package:maaser_tracker/widgets/expenses_item.dart';
import 'package:maaser_tracker/widgets/maaser_drawer.dart';
import 'package:provider/provider.dart';

class ExpensesList extends StatefulWidget {
  const ExpensesList({super.key, required this.transactionType});

  final TransactionType transactionType;

  @override
  State<ExpensesList> createState() => _ExpensesListState();
}

class _ExpensesListState extends State<ExpensesList> {
  late int _gregorianYear;
  late int _hebrewYear;
  bool _isHebrew = false;
  String? _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _gregorianYear = now.year;
    _hebrewYear = JewishDate.fromDateTime(now).getJewishYear();
  }

  int get _year => _isHebrew ? _hebrewYear : _gregorianYear;

  String get _title {
    switch (widget.transactionType) {
      case TransactionType.income:
        return 'Income';
      case TransactionType.maaser:
        return 'Maaser';
      case TransactionType.deductions:
        return 'Maaser Deductions';
    }
  }

  IconData get _icon {
    switch (widget.transactionType) {
      case TransactionType.income:
        return Icons.trending_up_rounded;
      case TransactionType.maaser:
        return Icons.volunteer_activism_rounded;
      case TransactionType.deductions:
        return Icons.remove_circle_outline;
    }
  }

  int get _drawerIndex {
    switch (widget.transactionType) {
      case TransactionType.income:
        return 1;
      case TransactionType.maaser:
        return 2;
      case TransactionType.deductions:
        return 3;
    }
  }

  Future<void> _pickYear() async {
    var hebrew = _isHebrew;
    var year = _year;
    final result = await showModalBottomSheet<_YearSelection>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Select a year',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        )),
                const SizedBox(height: 16),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Gregorian')),
                    ButtonSegment(value: true, label: Text('Hebrew')),
                  ],
                  selected: {hebrew},
                  onSelectionChanged: (value) => setSheetState(() {
                    hebrew = value.first;
                    year = hebrew ? _hebrewYear : _gregorianYear;
                  }),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Previous year',
                      onPressed: () => setSheetState(() => year--),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    SizedBox(
                      width: 120,
                      child: Text(year.toString(),
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    IconButton(
                      tooltip: 'Next year',
                      onPressed: () => setSheetState(() => year++),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.pop(
                    context,
                    _YearSelection(isHebrew: hebrew, year: year),
                  ),
                  child: const Text('View year'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _isHebrew = result.isHebrew;
      if (_isHebrew) {
        _hebrewYear = result.year;
      } else {
        _gregorianYear = result.year;
      }
      _selectedMonth = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CashFlowProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.cashFlows.isEmpty) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (provider.loadError != null && provider.cashFlows.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: Text(_title)),
            drawer: MaaserDrawer(selectedIndex: _drawerIndex),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Transactions could not be loaded. Check your connection and try again.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        final yearEntries = provider.getFilteredCashFlows(
          transactionType: widget.transactionType,
          year: _year.toString(),
          isHebrew: _isHebrew,
        );
        final months = provider.getMonthsForYear(_year.toString(), _isHebrew);
        final summaries = months
            .map((month) => _MonthSummary(
                  label: month,
                  entries: provider.getFilteredCashFlows(
                    transactionType: widget.transactionType,
                    month: month,
                    year: _year.toString(),
                    isHebrew: _isHebrew,
                  ),
                ))
            .toList();
        final visibleEntries = _selectedMonth == null
            ? yearEntries
            : yearEntries.where((entry) {
                final month = _isHebrew
                    ? provider.hebrewDateFormatter.formatMonth(entry.hebrewDate)
                    : DateFormat.MMMM().format(entry.date);
                return month == _selectedMonth;
              }).toList();
        final total =
            yearEntries.fold<double>(0, (sum, item) => sum + item.amount);
        final activeMonths =
            summaries.where((month) => month.entries.isNotEmpty).length;
        final average = activeMonths == 0 ? 0.0 : total / activeMonths;
        final money = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

        return Scaffold(
          appBar: AppBar(title: Text(_title)),
          drawer: MaaserDrawer(selectedIndex: _drawerIndex),
          floatingActionButton: FloatingActionButton(
            onPressed: () => provider.openAddCashFlowOverlay(
              context,
              widget.transactionType,
            ),
            child: const Icon(Icons.add),
          ),
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Year overview',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w700)),
                            OutlinedButton.icon(
                              onPressed: _pickYear,
                              icon: const Icon(Icons.calendar_month_rounded),
                              label:
                                  Text('$_year${_isHebrew ? ' • Hebrew' : ''}'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _OverviewCard(
                          title: 'Total $_title',
                          amount: money.format(total),
                          detail:
                              '${yearEntries.length} ${yearEntries.length == 1 ? 'entry' : 'entries'}',
                          icon: _icon,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _SmallStat(
                                label: 'Monthly average',
                                value: money.format(average),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _SmallStat(
                                label: 'Active months',
                                value: '$activeMonths of ${summaries.length}',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        Text('Monthly Snapshots',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 142,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: summaries.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final summary = summaries[index];
                              return _MonthCard(
                                summary: summary,
                                selected: _selectedMonth == summary.label,
                                onTap: () => setState(() {
                                  _selectedMonth =
                                      _selectedMonth == summary.label
                                          ? null
                                          : summary.label;
                                }),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 28),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_selectedMonth ?? 'Recent activity',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w600)),
                            if (_selectedMonth != null)
                              TextButton(
                                onPressed: () =>
                                    setState(() => _selectedMonth = null),
                                child: const Text('Show all'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
                if (visibleEntries.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          _selectedMonth == null
                              ? 'No $_title entries for this year yet. Add one with the + button.'
                              : 'No $_title entries in $_selectedMonth.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => provider.openAddCashFlowOverlay(
                              context,
                              widget.transactionType,
                              cashFlow: visibleEntries[index],
                            ),
                            child: ExpenseItem(expense: visibleEntries[index]),
                          ),
                        ),
                        childCount: visibleEntries.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard(
      {required this.title,
      required this.amount,
      required this.detail,
      required this.icon});
  final String title;
  final String amount;
  final String detail;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: colors.onPrimaryContainer.withOpacity(.1),
              foregroundColor: colors.onPrimaryContainer,
              child: Icon(icon),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 4),
                  Text(amount,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colors.onPrimaryContainer,
                              )),
                  Text(detail, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallStat extends StatelessWidget {
  const _SmallStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 6),
              Text(value,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      );
}

class _MonthSummary {
  const _MonthSummary({required this.label, required this.entries});
  final String label;
  final List<CashFlow> entries;
  double get total => entries.fold(0, (sum, item) => sum + item.amount);
}

class _MonthCard extends StatelessWidget {
  const _MonthCard(
      {required this.summary, required this.selected, required this.onTap});
  final _MonthSummary summary;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: 176,
      child: Card(
        elevation: 0,
        color:
            selected ? colors.primaryContainer : colors.surfaceContainerHighest,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(summary.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const Spacer(),
                Text(NumberFormat.currency(symbol: '\$').format(summary.total),
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                    '${summary.entries.length} ${summary.entries.length == 1 ? 'entry' : 'entries'}',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _YearSelection {
  const _YearSelection({required this.isHebrew, required this.year});
  final bool isHebrew;
  final int year;
}
