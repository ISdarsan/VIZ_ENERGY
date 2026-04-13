import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/theme.dart';
import '../core/utils.dart';
import '../widgets/speedometer_gauge.dart';
import '../widgets/glass_card.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _supabase = Supabase.instance.client;
  double _power = 0.0;
  double _voltage = 0.0;
  double _current = 0.0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _fetchLiveMetrics();
    // Refresh every 5 seconds
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _fetchLiveMetrics();
    });
  }

  Future<void> _fetchLiveMetrics() async {
    try {
      // Use RPC for faster fetching
      final response = await _supabase.rpc('get_latest_metrics');
      final data = response is List ? response.first : response;

      if (mounted) {
        setState(() {
          _power = fD(data['power']);
          _voltage = fD(data['voltage']);
          _current = fD(data['current']);
        });
      }
    } catch (e) {
      // Fallback
      final response = await _supabase.from('energy_logs').select().order('created_at', ascending: false).limit(1).single();
      if (mounted) {
        setState(() {
          _power = fD(response['power']);
          _voltage = fD(response['voltage']);
          _current = fD(response['current']);
        });
      }
    }
  }

  double _getDynamicMax() {
    if (_power <= 40) return 50.0;
    if (_power <= 80) return 100.0;
    if (_power <= 200) return 250.0;
    if (_power <= 400) return 500.0;
    return 1000.0;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.5),
            radius: 1.5,
            colors: [
              Color(0xFF141A21),
              AppTheme.slateBlack,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                const Text(
                  "LIVE CONSUMPTION",
                  style: TextStyle(
                    letterSpacing: 4,
                    fontSize: 14,
                    fontWeight: FontWeight.w300,
                    color: AppTheme.cyberCyan,
                  ),
                ),
                const SizedBox(height: 40),
                
                // Central Gauge
                Center(
                  child: SpeedometerGauge(
                    value: _power,
                    max: _getDynamicMax(),
                  ),
                ),
                
                const SizedBox(height: 60),
                
                // Secondary Metrics
                Row(
                  children: [
                    Expanded(
                      child: GlassCard(
                        height: 120,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.bolt, color: AppTheme.cyberCyan),
                            const SizedBox(height: 8),
                            Text(
                              "${_voltage.toStringAsFixed(1)} V",
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                            const Text("Voltage", style: TextStyle(color: Colors.white60)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: GlassCard(
                        height: 120,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.speed, color: AppTheme.royalPurple),
                            const SizedBox(height: 8),
                            Text(
                              "${_current.toStringAsFixed(2)} A",
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                            const Text("Current", style: TextStyle(color: Colors.white60)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                
                // Bottom Status Tooltip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.cyberCyan.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: AppTheme.cyberCyan.withOpacity(0.3)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle, color: AppTheme.cyberCyan, size: 16),
                      SizedBox(width: 8),
                      Text(
                        "System Online",
                        style: TextStyle(color: AppTheme.cyberCyan, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
