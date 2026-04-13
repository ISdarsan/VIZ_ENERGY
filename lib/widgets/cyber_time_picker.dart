import 'package:flutter/material.dart';
import '../core/theme.dart';

class CyberTimePicker extends StatefulWidget {
  final TimeOfDay initialTime;
  final ValueChanged<TimeOfDay> onTimeChanged;

  const CyberTimePicker({
    super.key,
    required this.initialTime,
    required this.onTimeChanged,
  });

  @override
  State<CyberTimePicker> createState() => _CyberTimePickerState();
}

class _CyberTimePickerState extends State<CyberTimePicker> {
  late int _hour;
  late int _minute;

  @override
  void initState() {
    super.initState();
    _hour = widget.initialTime.hour;
    _minute = widget.initialTime.minute;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF141A21),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "SET SCHEDULE",
            style: TextStyle(letterSpacing: 4, color: AppTheme.cyberCyan, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildPickerColumn(24, _hour, (val) => setState(() => _hour = val), "HRS"),
              const Text(":", style: TextStyle(fontSize: 40, color: Colors.white24)),
              _buildPickerColumn(60, _minute, (val) => setState(() => _minute = val), "MIN"),
            ],
          ),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: () {
              widget.onTimeChanged(TimeOfDay(hour: _hour, minute: _minute));
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.cyberCyan,
              foregroundColor: Colors.black,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: const Text("CONFIRM TIME", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildPickerColumn(int max, int current, ValueChanged<int> onChanged, String label) {
    return Column(
      children: [
        SizedBox(
          height: 150,
          width: 80,
          child: ListWheelScrollView.useDelegate(
            itemExtent: 50,
            perspective: 0.005,
            diameterRatio: 1.2,
            physics: const FixedExtentScrollPhysics(),
            onSelectedItemChanged: onChanged,
            childDelegate: ListWheelChildBuilderDelegate(
              builder: (context, index) {
                final isSelected = index == current;
                return Center(
                  child: Text(
                    index.toString().padLeft(2, '0'),
                    style: TextStyle(
                      fontSize: isSelected ? 32 : 24,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? AppTheme.cyberCyan : Colors.white24,
                    ),
                  ),
                );
              },
              childCount: max,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.white38, letterSpacing: 2)),
      ],
    );
  }
}
