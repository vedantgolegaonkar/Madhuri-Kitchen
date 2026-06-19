import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

import '../core/theme/theme.dart';
import '../core/state/app_state.dart';
import '../core/state/app_state_provider.dart';
import '../widgets/widgets.dart';
import '../utils/report_exporter.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedRange = 'This Month';
  DateTime _startDate = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _endDate = DateTime(DateTime.now().year, DateTime.now().month + 1, 0);

  final NumberFormat _currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  void _onRangeChanged(String range) {
    setState(() {
      _selectedRange = range;
      final now = DateTime.now();
      if (range == 'This Month') {
        _startDate = DateTime(now.year, now.month, 1);
        _endDate = DateTime(now.year, now.month + 1, 0);
      } else if (range == 'Last 3 Months') {
        _startDate = DateTime(now.year, now.month - 2, 1);
        _endDate = DateTime(now.year, now.month + 1, 0);
      } else if (range == 'This Year') {
        _startDate = DateTime(now.year, 1, 1);
        _endDate = DateTime(now.year, 12, 31);
      }
    });
  }

  void _exportReport(String format, AppState appState, ReportsMetrics metrics) {
    if (format == 'PDF') {
      ReportExporter.exportToPdf(
        context: context,
        appState: appState,
        startDate: _startDate,
        endDate: _endDate,
        selectedRange: _selectedRange,
        metrics: metrics,
      );
    } else {
      ReportExporter.exportToExcel(
        context: context,
        appState: appState,
        startDate: _startDate,
        endDate: _endDate,
        selectedRange: _selectedRange,
        metrics: metrics,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final metrics = appState.getReportsMetrics(_startDate, _endDate);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedRange,
                icon: const Icon(Icons.arrow_drop_down_rounded, color: AppColors.primary),
                style: AppTypography.bodyMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                onChanged: (value) {
                  if (value != null) _onRangeChanged(value);
                },
                items: ['This Month', 'Last 3 Months', 'This Year'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildExportActions(appState, metrics),
            AppSpacing.vLg,
            _buildRevenueOverviewCards(metrics),
            AppSpacing.vLg,
            _buildTrendChart(appState),
            AppSpacing.vLg,
            _buildRevenueSplitPieChart(metrics),
            AppSpacing.vLg,
            _buildTopCustomers(metrics),
          ],
        ),
      ),
    );
  }

  Widget _buildExportActions(AppState appState, ReportsMetrics metrics) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        OutlinedButton.icon(
          onPressed: () => _exportReport('PDF', appState, metrics),
          icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
          label: const Text('Export PDF'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.danger,
            side: const BorderSide(color: AppColors.danger),
          ),
        ),
        AppSpacing.hSm,
        OutlinedButton.icon(
          onPressed: () => _exportReport('Excel', appState, metrics),
          icon: const Icon(Icons.table_chart_rounded, size: 18),
          label: const Text('Export Excel'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.successDark,
            side: const BorderSide(color: AppColors.successDark),
          ),
        ),
      ],
    );
  }

  Widget _buildRevenueOverviewCards(ReportsMetrics metrics) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'Expected Revenue',
                amount: metrics.expectedRevenue,
                icon: Icons.account_balance_wallet_rounded,
                color: AppColors.primary,
                gradient: [AppColors.primary, AppColors.primaryLighter],
              ),
            ),
          ],
        ),
        AppSpacing.vSm,
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'Collected',
                amount: metrics.collectedRevenue,
                icon: Icons.check_circle_rounded,
                color: AppColors.success,
                gradient: [AppColors.success, AppColors.successLight],
              ),
            ),
            AppSpacing.hSm,
            Expanded(
              child: _buildMetricCard(
                title: 'Pending',
                amount: metrics.pendingRevenue,
                icon: Icons.pending_actions_rounded,
                color: AppColors.danger,
                gradient: [AppColors.dangerDark, AppColors.dangerLight],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard({required String title, required double amount, required IconData icon, required Color color, required List<Color> gradient}) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppSpacing.borderRadiusLg,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: AppTypography.caption.copyWith(color: Colors.white.withOpacity(0.9)),
              ),
              Icon(icon, color: Colors.white.withOpacity(0.8), size: 20),
            ],
          ),
          AppSpacing.vSm,
          Text(
            _currencyFormat.format(amount),
            style: AppTypography.h3.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  List<FlSpot> _calculateTrendSpots(AppState appState) {
    final totalDays = _endDate.difference(_startDate).inDays;
    final interval = totalDays / 3.0;

    final List<double> values = [0.0, 0.0, 0.0, 0.0];

    // 1. Event revenues (advance paid, or full budget if completed)
    for (final event in appState.events) {
      if (event.status != StatusType.cancelled) {
        if (event.eventDate.isAfter(_startDate.subtract(const Duration(days: 1))) &&
            event.eventDate.isBefore(_endDate.add(const Duration(days: 1)))) {
          final diffDays = event.eventDate.difference(_startDate).inDays;
          int period = (diffDays / (interval == 0 ? 1 : interval)).floor();
          if (period < 0) period = 0;
          if (period > 3) period = 3;
          
          final collected = event.status == StatusType.completed ? event.budget : event.advancePaid;
          values[period] += collected;
        }
      }
    }

    // 2. Customer payments from history
    for (final customer in appState.customers) {
      for (final payment in customer.paymentHistory) {
        if (payment.date.isAfter(_startDate.subtract(const Duration(days: 1))) &&
            payment.date.isBefore(_endDate.add(const Duration(days: 1)))) {
          final diffDays = payment.date.difference(_startDate).inDays;
          int period = (diffDays / (interval == 0 ? 1 : interval)).floor();
          if (period < 0) period = 0;
          if (period > 3) period = 3;
          
          values[period] += payment.amount;
        }
      }
    }

    return [
      FlSpot(0, values[0]),
      FlSpot(1, values[1]),
      FlSpot(2, values[2]),
      FlSpot(3, values[3]),
    ];
  }

  Widget _buildTrendChart(AppState appState) {
    final spots = _calculateTrendSpots(appState);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: AppSpacing.borderRadiusLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Revenue Trend', style: AppTypography.title),
          AppSpacing.vLg,
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (value) => FlLine(color: AppColors.border, strokeWidth: 1)),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 42,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value >= 1000 ? '${(value / 1000).toStringAsFixed(0)}k' : value.toStringAsFixed(0),
                          style: const TextStyle(color: AppColors.textTertiary, fontSize: 10),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const style = TextStyle(color: AppColors.textTertiary, fontSize: 10, fontWeight: FontWeight.w500);
                        Widget text;
                        final index = value.toInt();
                        if (index < 0 || index > 3) return const SizedBox.shrink();

                        if (_selectedRange == 'This Month') {
                          final labels = ['Wk 1', 'Wk 2', 'Wk 3', 'Wk 4'];
                          text = Text(labels[index], style: style);
                        } else if (_selectedRange == 'Last 3 Months') {
                          final now = DateTime.now();
                          final m1 = DateFormat('MMM').format(DateTime(now.year, now.month - 2, 1));
                          final m2 = DateFormat('MMM').format(DateTime(now.year, now.month - 1, 1));
                          final m3 = DateFormat('MMM').format(now);
                          final labels = [m1, m2, m3, ''];
                          text = Text(labels[index], style: style);
                        } else {
                          final labels = ['Q1', 'Q2', 'Q3', 'Q4'];
                          text = Text(labels[index], style: style);
                        }
                        return SideTitleWidget(axisSide: meta.axisSide, child: text);
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: AppColors.secondary,
                    barWidth: 4,
                    isStrokeCapRound: true,
                    dotData: FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.secondarySurface.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueSplitPieChart(ReportsMetrics metrics) {
    double total = metrics.tiffinRevenue + metrics.eventRevenue;
    if (total == 0) total = 1; // Prevent division by zero

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: AppSpacing.borderRadiusLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Revenue Breakdown', style: AppTypography.title),
          AppSpacing.vLg,
          SizedBox(
            height: 180,
            child: Row(
              children: [
                Expanded(
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 4,
                      centerSpaceRadius: 40,
                      sections: [
                        PieChartSectionData(
                          color: AppColors.secondary,
                          value: metrics.eventRevenue,
                          title: '${((metrics.eventRevenue / total) * 100).toStringAsFixed(0)}%',
                          radius: 40,
                          titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        PieChartSectionData(
                          color: AppColors.success,
                          value: metrics.tiffinRevenue,
                          title: '${((metrics.tiffinRevenue / total) * 100).toStringAsFixed(0)}%',
                          radius: 40,
                          titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildIndicator(color: AppColors.secondary, text: 'Events', amount: metrics.eventRevenue),
                      AppSpacing.vSm,
                      _buildIndicator(color: AppColors.success, text: 'Tiffins', amount: metrics.tiffinRevenue),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicator({required Color color, required String text, required double amount}) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
            Text(_currencyFormat.format(amount), style: AppTypography.title.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildTopCustomers(ReportsMetrics metrics) {
    if (metrics.topCustomers.isEmpty) return const SizedBox();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: AppSpacing.borderRadiusLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Top Customers', style: AppTypography.title),
          AppSpacing.vSm,
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: metrics.topCustomers.length,
            separatorBuilder: (_, __) => const Divider(color: AppColors.border),
            itemBuilder: (context, index) {
              final customer = metrics.topCustomers[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: Text(customer.name[0], style: const TextStyle(color: AppColors.primary)),
                ),
                title: Text(customer.name, style: AppTypography.title),
                subtitle: Text(customer.subscriptionType, style: AppTypography.caption),
                trailing: Text(_currencyFormat.format(customer.monthlyRate), style: AppTypography.title.copyWith(color: AppColors.successDark, fontWeight: FontWeight.bold)),
              );
            },
          ),
        ],
      ),
    );
  }
}
