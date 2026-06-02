import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/reports_provider.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportsProvider>().loadReports();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<ReportsProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Reportes'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: DropdownButton<int>(
                  value: provider.selectedYear,
                  underline: const SizedBox(),
                  items: _buildYearItems(provider),
                  onChanged: (v) => provider.setYear(v!),
                ),
              ),
            ],
          ),
          body: provider.loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _PeriodSummary(provider: provider),
                    const SizedBox(height: 24),
                    Text('Ingresos vs Gastos Mensuales', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 260,
                      child: _MonthlyBarChart(provider: provider),
                    ),
                    const SizedBox(height: 32),
                    Text('Categorías con más Ingresos', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 12),
                    _TopCategoriesList(
                      items: provider.topIncomeCategories,
                      color: const Color(0xFF00C48C),
                    ),
                    const SizedBox(height: 24),
                    Text('Categorías con más Gastos', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 12),
                    _TopCategoriesList(
                      items: provider.topExpenseCategories,
                      color: const Color(0xFFFF5C5C),
                    ),
                    const SizedBox(height: 32),
                    Text('Distribución Anual', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: _YearlyPieChart(provider: provider),
                    ),
                  ],
                ),
        );
      },
    );
  }

  List<DropdownMenuItem<int>> _buildYearItems(ReportsProvider provider) {
    final currentYear = DateTime.now().year;
    final years = <int>[];
    for (int y = currentYear; y >= currentYear - 5; y--) {
      years.add(y);
    }
    return years.map((y) => DropdownMenuItem(value: y, child: Text('$y'))).toList();
  }
}

class _PeriodSummary extends StatelessWidget {
  final ReportsProvider provider;
  const _PeriodSummary({required this.provider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = provider.currentPeriod;
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    if (data.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(child: Text('Sin datos para este período', style: theme.textTheme.bodyMedium)),
        ),
      );
    }

    final income = (data['income'] as num?)?.toDouble() ?? 0;
    final expense = (data['expense'] as num?)?.toDouble() ?? 0;
    final balance = (data['balance'] as num?)?.toDouble() ?? 0;
    final transactions = data['total_transactions'] as int? ?? 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Resumen ${provider.selectedYear}', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            Row(
              children: [
                _SummaryItem(label: 'Transacciones', value: '$transactions', color: theme.colorScheme.onSurface),
                const SizedBox(width: 16),
                _SummaryItem(label: 'Ingresos', value: currencyFormat.format(income), color: const Color(0xFF00C48C)),
                const SizedBox(width: 16),
                _SummaryItem(label: 'Gastos', value: currencyFormat.format(expense), color: const Color(0xFFFF5C5C)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text('Balance: ', style: theme.textTheme.bodyMedium),
                Text(
                  currencyFormat.format(balance),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: balance >= 0 ? const Color(0xFF00C48C) : const Color(0xFFFF5C5C),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SummaryItem({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}

class _MonthlyBarChart extends StatelessWidget {
  final ReportsProvider provider;
  const _MonthlyBarChart({required this.provider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (provider.monthlyData.isEmpty) {
      return Center(child: Text('Sin datos mensuales', style: theme.textTheme.bodyMedium));
    }

    final maxValue = provider.monthlyData.fold<double>(0, (max, m) {
      final income = (m['income'] as num?)?.toDouble() ?? 0;
      final expense = (m['expense'] as num?)?.toDouble() ?? 0;
      return [max, income, expense].reduce((a, b) => a > b ? a : b);
    });

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxValue * 1.2,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final monthNames = [
                'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
                'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
              ];
              final monthIdx = int.tryParse(provider.monthlyData[groupIndex]['month'] as String? ?? '') ?? 1;
              final label = rodIndex == 0 ? 'Ingresos' : 'Gastos';
              final currency = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
              return BarTooltipItem(
                '${monthNames[monthIdx - 1]}\n$label: ${currency.format(rod.toY)}',
                TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= provider.monthlyData.length) return const SizedBox();
                final month = provider.monthlyData[idx]['month'] as String? ?? '';
                final monthNames = [
                  'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
                  'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
                ];
                final m = int.tryParse(month) ?? 1;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(monthNames[m - 1], style: TextStyle(fontSize: 11, color: theme.textTheme.bodyMedium?.color)),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: false,
            ),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        barGroups: provider.monthlyData.asMap().entries.map((entry) {
          final income = (entry.value['income'] as num?)?.toDouble() ?? 0;
          final expense = (entry.value['expense'] as num?)?.toDouble() ?? 0;
          return BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(toY: income, color: const Color(0xFF00C48C), width: 12, borderRadius: BorderRadius.circular(4)),
              BarChartRodData(toY: expense, color: const Color(0xFFFF5C5C), width: 12, borderRadius: BorderRadius.circular(4)),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _TopCategoriesList extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final Color color;
  const _TopCategoriesList({required this.items, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    if (items.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(child: Text('Sin datos', style: theme.textTheme.bodyMedium)),
        ),
      );
    }

    final maxTotal = items.fold<double>(0, (max, m) {
      final total = (m['total'] as num?)?.toDouble() ?? 0;
      return total > max ? total : max;
    });

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: items.map((item) {
            final category = item['category'] as String? ?? '';
            final total = (item['total'] as num?)?.toDouble() ?? 0;
            final count = item['count'] as int? ?? 0;
            final pct = maxTotal > 0 ? total / maxTotal : 0.0;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(child: Text(category, style: theme.textTheme.labelLarge, overflow: TextOverflow.ellipsis)),
                      Text(currencyFormat.format(total), style: TextStyle(fontWeight: FontWeight.w700, color: color)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('$count transacciones', style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: pct,
                      backgroundColor: color.withValues(alpha: 0.12),
                      valueColor: AlwaysStoppedAnimation(color),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _YearlyPieChart extends StatelessWidget {
  final ReportsProvider provider;
  const _YearlyPieChart({required this.provider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (provider.yearlyData.isEmpty) {
      return Center(child: Text('Sin datos anuales', style: theme.textTheme.bodyMedium));
    }

    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 0);

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: PieChart(
            PieChartData(
              sections: provider.yearlyData.asMap().entries.map((entry) {
                final income = (entry.value['income'] as num?)?.toDouble() ?? 0;
                final expense = (entry.value['expense'] as num?)?.toDouble() ?? 0;
                final year = entry.value['year'] as String? ?? '';
                return PieChartSectionData(
                  color: entry.key == provider.yearlyData.length - 1
                      ? const Color(0xFF00C48C)
                      : Colors.primaries[entry.key % Colors.primaries.length],
                  value: income + expense,
                  title: year,
                  radius: 40,
                  titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                );
              }).toList(),
              sectionsSpace: 2,
              centerSpaceRadius: 30,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: provider.yearlyData.map((data) {
              final year = data['year'] as String? ?? '';
              final income = (data['income'] as num?)?.toDouble() ?? 0;
              final expense = (data['expense'] as num?)?.toDouble() ?? 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(year, style: theme.textTheme.labelLarge),
                    Text('I: ${currencyFormat.format(income)}  G: ${currencyFormat.format(expense)}',
                        style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11)),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
