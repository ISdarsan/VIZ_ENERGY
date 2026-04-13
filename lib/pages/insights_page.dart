import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/theme.dart';
import '../core/utils.dart';
import '../widgets/glass_card.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  final _supabase = Supabase.instance.client;
  List<FlSpot> _chartData = [];
  double _dailyCost = 0.0;
  double _monthlyBill = 0.0;
  double _dailyKwh = 0.0;
  String _selectedTimeline = "Daily";

  @override
  void initState() {
    super.initState();
    _fetchAnalytics();
  }

  Future<void> _fetchAnalytics() async {
    try {
      // 1. Fetch historical logs via RPC
      final logsResponse = await _supabase.rpc('get_historical_metrics');
      final List<dynamic> logs = List<dynamic>.from(logsResponse);

      // 2. Fetch latest prediction
      final response = await _supabase.from('predictions').select().order('created_at', ascending: false).limit(1);
      final prediction = response.isNotEmpty ? response.first : {'daily_forecast_cost': 0, 'monthly_forecast_bill': 0, 'predicted_power': 0};

      if (mounted) {
        setState(() {
          final reversedLogs = List.from(logs.reversed);
          _chartData = reversedLogs.asMap().entries.map((e) {
            return FlSpot(e.key.toDouble(), fD(e.value['power']));
          }).toList();

          _dailyCost = fD(prediction['daily_forecast_cost']);
          _monthlyBill = fD(prediction['monthly_forecast_bill']);
          _dailyKwh = fD(prediction['predicted_power']) / 1000;
        });
      }
    } catch (e) {
      debugPrint("Error fetching analytics: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(1.0, -0.8),
            radius: 1.5,
            colors: [
              Color(0xFF0D1217),
              AppTheme.slateBlack,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "ANALYTICS",
                      style: AppTheme.darkTheme.textTheme.displayLarge?.copyWith(fontSize: 24),
                    ),
                    _buildTimelineToggle(),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  "Power Consumption Trends & Forecast",
                  style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12, letterSpacing: 1),
                ),
                const SizedBox(height: 40),
                
                // Main Chart
                SizedBox(
                  height: 250,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: _chartData.isEmpty ? [const FlSpot(0, 0)] : _chartData,
                          isCurved: true,
                          curveSmoothness: 0.4,
                          gradient: const LinearGradient(
                            colors: [AppTheme.cyberCyan, AppTheme.royalPurple],
                          ),
                          barWidth: 4,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppTheme.cyberCyan.withOpacity(0.15),
                                AppTheme.cyberCyan.withOpacity(0.0),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // Summary Tiles
                _buildSummaryTile("Predicted kWh/Day", "${_dailyKwh.toStringAsFixed(2)} kWh", Icons.bolt),
                const SizedBox(height: 16),
                _buildSummaryTile("Forecast Daily Cost", "₹ ${_dailyCost.toStringAsFixed(2)}", Icons.payments_outlined),
                const SizedBox(height: 16),
                _buildSummaryTile("Monthly Prediction", "₹ ${_monthlyBill.toStringAsFixed(2)}", Icons.account_balance_wallet),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineToggle() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.slateCard,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: ["Daily", "Weekly"].map((t) {
          final isSelected = _selectedTimeline == t;
          return GestureDetector(
            onTap: () => setState(() => _selectedTimeline = t),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.cyberCyan : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                t,
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSummaryTile(String title, String value, IconData icon) {
    return GlassCard(
      height: 80,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.cyberCyan.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppTheme.cyberCyan, size: 20),
            ),
            const SizedBox(width: 16),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const Spacer(),
            Icon(Icons.chevron_right, color: Colors.white.withOpacity(0.3)),
          ],
        ),
      ),
    );
  }
}
