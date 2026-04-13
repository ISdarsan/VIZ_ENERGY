import 'package:flutter/material.dart';
import '../core/theme.dart';

class ProTimePicker extends StatefulWidget {
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final Function(TimeOfDay start, TimeOfDay end) onSave;

  const ProTimePicker({
    super.key,
    required this.startTime,
    required this.endTime,
    required this.onSave,
  });

  @override
  State<ProTimePicker> createState() => _ProTimePickerState();
}

class _ProTimePickerState extends State<ProTimePicker> {
  late FixedExtentScrollController _startHourController;
  late FixedExtentScrollController _startMinController;
  late FixedExtentScrollController _endHourController;
  late FixedExtentScrollController _endMinController;

  bool _isSettingStart = true;
  late int _startH, _startM, _endH, _endM;

  @override
  void initState() {
    super.initState();
    _startH = widget.startTime.hour;
    _startM = widget.startTime.minute;
    _endH = widget.endTime.hour;
    _endM = widget.endTime.minute;

    _startHourController = FixedExtentScrollController(initialItem: _startH);
    _startMinController = FixedExtentScrollController(initialItem: _startM);
    _endHourController = FixedExtentScrollController(initialItem: _endH);
    _endMinController = FixedExtentScrollController(initialItem: _endM);
  }

  @override
  void dispose() {
    _startHourController.dispose();
    _startMinController.dispose();
    _endHourController.dispose();
    _endMinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: const BoxDecoration(
        color: AppTheme.slateCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("SET SCHEDULE", style: AppTheme.darkTheme.textTheme.titleLarge),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          const SizedBox(height: 24),
          
          // Segmented Toggle for Start/End
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppTheme.slateBlack,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _buildSegment("START TIME", _isSettingStart, () => setState(() => _isSettingStart = true)),
                _buildSegment("END TIME", !_isSettingStart, () => setState(() => _isSettingStart = false)),
              ],
            ),
          ),
          
          const SizedBox(height: 40),
          
          // Selection Wheels
          SizedBox(
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Selection Indicator
                Container(
                  height: 44,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppTheme.cyberCyan.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.cyberCyan.withOpacity(0.2)),
                  ),
                ),
                
                // Actual Wheels
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildWheel(
                      _isSettingStart ? _startHourController : _endHourController, 
                      24, 
                      (val) => setState(() => _isSettingStart ? _startH = val : _endH = val)
                    ),
                    const Text(":", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white24)),
                    _buildWheel(
                      _isSettingStart ? _startMinController : _endMinController, 
                      60, 
                      (val) => setState(() => _isSettingStart ? _startM = val : _endM = val)
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 40),
          
          // Confirm Button
          ElevatedButton(
            onPressed: () {
              widget.onSave(
                TimeOfDay(hour: _startH, minute: _startM),
                TimeOfDay(hour: _endH, minute: _endM),
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.cyberCyan,
              foregroundColor: Colors.black,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              elevation: 4,
            ),
            child: const Text("CONFIRM DURATION", style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
          ),
        ],
      ),
    );
  }

  Widget _buildSegment(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? AppTheme.slateCard : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: active ? AppTheme.cyberCyan : Colors.white24,
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWheel(FixedExtentScrollController controller, int count, ValueChanged<int> onChanged) {
    return SizedBox(
      width: 70,
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        itemExtent: 44,
        perspective: 0.005,
        diameterRatio: 1.2,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: onChanged,
        childDelegate: ListWheelChildBuilderDelegate(
          builder: (context, index) {
            return Center(
              child: Text(
                index.toString().padLeft(2, '0'),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.normal),
              ),
            );
          },
          childCount: count,
        ),
      ),
    );
  }
}
