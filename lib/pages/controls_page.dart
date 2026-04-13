import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/theme.dart';
import '../widgets/smart_device_card.dart';
import '../widgets/pro_time_picker.dart';

class ControlsPage extends StatefulWidget {
  const ControlsPage({super.key});

  @override
  State<ControlsPage> createState() => _ControlsPageState();
}

class _ControlsPageState extends State<ControlsPage> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _devices = [];
  Timer? _automationTimer;

  @override
  void initState() {
    super.initState();
    _fetchDevices();
    _startAutomationEngine();
  }

  @override
  void dispose() {
    _automationTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchDevices() async {
    try {
      final response = await _supabase.from('device_status').select();
      if (mounted) {
        setState(() {
          _devices = List<Map<String, dynamic>>.from(response);
          // Sort to keep "Light 1" then "Light 2"
          _devices.sort((a, b) => (a['device_name'] ?? "").compareTo(b['device_name'] ?? ""));
        });
      }
    } catch (e) {
      debugPrint("Error fetching devices: $e");
    }
  }

  void _startAutomationEngine() {
    _automationTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      final now = TimeOfDay.fromDateTime(DateTime.now());
      final nowStr = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

      for (var device in _devices) {
        final bool isActive = device['is_schedule_active'] ?? false;
        final String? sTime = device['start_time'];
        final String? eTime = device['end_time'];
        final bool isOn = device['is_on'] ?? false;

        if (isActive) {
          if (sTime == nowStr && !isOn) {
            _toggleDevice(device['id'], true);
            debugPrint("Automation [START]: ON -> ${device['device_name']}");
          } else if (eTime == nowStr && isOn) {
            _toggleDevice(device['id'], false);
            debugPrint("Automation [END]: OFF -> ${device['device_name']}");
          }
        }
      }
    });
  }

  Future<void> _toggleDevice(int id, bool status) async {
    try {
      await _supabase.rpc('toggle_device', params: {'device_id': id, 'status': status});
      _fetchDevices();
    } catch (e) {
      await _supabase.from('device_status').update({'is_on': status}).eq('id', id);
      _fetchDevices();
    }
  }

  Future<void> _saveSchedule(int id, String start, String end, bool active) async {
    try {
      await _supabase.rpc('update_dual_schedule', params: {
        'dev_id': id,
        's_time': start,
        'e_time': end,
        'active': active,
      });
      _fetchDevices();
    } catch (e) {
      // Fallback
      await _supabase.from('device_status').update({
        'start_time': start,
        'end_time': end,
        'is_schedule_active': active,
      }).eq('id', id);
      _fetchDevices();
    }
  }

  void _showProPicker(Map<String, dynamic> device) {
    // Parse existing times or default
    TimeOfDay parse(String? t) {
      if (t == null) return const TimeOfDay(hour: 0, minute: 0);
      try {
        final parts = t.split(':');
        return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      } catch (_) {
        return const TimeOfDay(hour: 0, minute: 0);
      }
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ProTimePicker(
        startTime: parse(device['start_time']),
        endTime: parse(device['end_time']),
        onSave: (start, end) {
          final sStr = "${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')}";
          final eStr = "${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}";
          _saveSchedule(device['id'], sStr, eStr, true);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-1.0, -0.7),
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
                const SizedBox(height: 20),
                const Text(
                  "SMART CONTROL",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -1),
                ),
                const Text(
                  "CONNECTED NODES: 02",
                  style: TextStyle(color: AppTheme.cyberCyan, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 2),
                ),
                const SizedBox(height: 32),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _devices.length,
                  itemBuilder: (context, index) {
                    final d = _devices[index];
                    return SmartDeviceCard(
                      name: d['device_name'] ?? "Device",
                      isOn: d['is_on'] ?? false,
                      isScheduleActive: d['is_schedule_active'] ?? false,
                      startTime: d['start_time'],
                      endTime: d['end_time'],
                      onToggle: () => _toggleDevice(d['id'], !(d['is_on'] ?? false)),
                      onScheduleToggle: () => _saveSchedule(
                        d['id'], 
                        d['start_time'] ?? "18:00", 
                        d['end_time'] ?? "22:00", 
                        !(d['is_schedule_active'] ?? false)
                      ),
                      onSetSchedule: () => _showProPicker(d),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
