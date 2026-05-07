import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  late TabController _tabController;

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
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatórios'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.accent,
          labelColor: AppTheme.accent,
          unselectedLabelColor: AppTheme.textSecondary,
          tabs: const [
            Tab(text: 'Por Pessoa'),
            Tab(text: 'Por Categoria'),
          ],
        ),
      ),
      body: Column(
        children: [
          MonthNavigator(
            currentMonth: _selectedMonth,
            onChanged: (m) => setState(() => _selectedMonth = m),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _PersonReport(month: _selectedMonth),
                _CategoryReport(month: _selectedMonth),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Per-person report ─────────────────────────────────────────

class _PersonReport extends StatelessWidget {
  final DateTime month;
  const _PersonReport({required this.month});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final cards = provider.cards;

    // Build person list: titular + dependents
    final persons = <({String? id, String name, String emoji})>[
      (id: null, name: 'Titular (Eu)', emoji: '👤'),
      ...provider.dependents.map((d) => (id: d.id, name: d.name, emoji: d.emoji ?? '👤')),
    ];

    final totalMonth = cards.fold(0.0, (sum, c) =>
      sum + provider.getTotalForCardAndMonth(c.id, month.year, month.month));

    return ListView(
      children: [
        // Summary total
        GlassCard(
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.pie_chart_outline, color: AppTheme.accent),
                  const SizedBox(width: 12),
                  Text('Total geral do mês',
                    style: Theme.of(context).textTheme.titleMedium),
                  const Spacer(),
                  AmountText(totalMonth, fontSize: 20),
                ],
              ),
            ],
          ),
        ),

        SectionHeader(title: 'GASTO POR PESSOA'),

        ...persons.map((person) {
          final total = provider.getTotalForDependentAndMonth(
            person.id, month.year, month.month);
          if (total == 0) return const SizedBox.shrink();

          final byCard = provider.getBreakdownByCardForDependent(
            person.id, month.year, month.month);

          return GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(person.emoji, style: const TextStyle(fontSize: 32)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(person.name,
                            style: Theme.of(context).textTheme.titleMedium),
                          Text('${byCard.length} cartão${byCard.length != 1 ? 'ões' : ''}',
                            style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    AmountText(total, fontSize: 20),
                  ],
                ),
                if (byCard.isNotEmpty) ...[
                  const Divider(height: 20),
                  ...byCard.entries.map((e) {
                    final card = provider.getCardById(e.key);
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          const SizedBox(width: 8),
                          const Icon(Icons.credit_card_outlined,
                            size: 16, color: AppTheme.textSecondary),
                          const SizedBox(width: 8),
                          Text(card?.name ?? '—',
                            style: Theme.of(context).textTheme.bodyMedium),
                          const Spacer(),
                          AmountText(e.value, fontSize: 14,
                            color: AppTheme.textSecondary),
                        ],
                      ),
                    );
                  }),
                ],
                // Progress bar
                if (totalMonth > 0) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: total / totalMonth,
                      backgroundColor: AppTheme.divider,
                      color: AppTheme.accent,
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(total / totalMonth * 100).toStringAsFixed(1)}% do total',
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                  ),
                ],
              ],
            ),
          );
        }),
        const SizedBox(height: 32),
      ],
    );
  }
}

// ─── Per-category report ───────────────────────────────────────

class _CategoryReport extends StatelessWidget {
  final DateTime month;
  const _CategoryReport({required this.month});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    // Group purchases by category
    final allPurchases = provider.purchases.where((p) =>
      p.installmentForMonth(month.year, month.month) > 0).toList();

    final byCategory = <String?, double>{};
    for (final p in allPurchases) {
      final amount = p.installmentForMonth(month.year, month.month);
      byCategory[p.categoryId] = (byCategory[p.categoryId] ?? 0) + amount;
    }

    final total = byCategory.values.fold(0.0, (a, b) => a + b);

    if (total == 0) {
      return const EmptyState(
        emoji: '📊',
        title: 'Sem dados neste mês',
        subtitle: 'Registre compras para ver o relatório por categoria.',
      );
    }

    final entries = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final pieColors = [
      AppTheme.accent, AppTheme.accentAlt, const Color(0xFFFF6B6B),
      const Color(0xFFFFB347), const Color(0xFFAC92EC), const Color(0xFF4FC3F7),
      const Color(0xFF96CEB4), const Color(0xFFDDA0DD),
    ];

    return ListView(
      children: [
        // Pie chart
        GlassCard(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: entries.asMap().entries.map((e) {
                  final pct = e.value.value / total;
                  final color = pieColors[e.key % pieColors.length];
                  return PieChartSectionData(
                    value: e.value.value,
                    color: color,
                    radius: 70,
                    title: pct > 0.05 ? '${(pct * 100).toStringAsFixed(0)}%' : '',
                    titleStyle: const TextStyle(
                      color: Colors.white, fontSize: 12,
                      fontWeight: FontWeight.bold),
                  );
                }).toList(),
                sectionsSpace: 2,
                centerSpaceRadius: 40,
              ),
            ),
          ),
        ),

        SectionHeader(title: 'CATEGORIAS'),

        ...entries.asMap().entries.map((e) {
          final cat = provider.getCategoryById(e.value.key);
          final color = pieColors[e.key % pieColors.length];
          final pct = e.value.value / total;

          return GlassCard(
            child: Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(cat?.icon ?? '📦',
                      style: const TextStyle(fontSize: 22)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(cat?.name ?? 'Sem categoria',
                        style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: pct,
                          backgroundColor: AppTheme.divider,
                          color: color,
                          minHeight: 4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    AmountText(e.value.value, fontSize: 14),
                    Text('${(pct * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 11)),
                  ],
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 32),
      ],
    );
  }
}
