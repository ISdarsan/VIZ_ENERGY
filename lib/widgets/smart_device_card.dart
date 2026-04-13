import 'package:flutter/material.dart' hide BoxDecoration, BoxShadow;
import 'package:flutter_inset_shadow/flutter_inset_shadow.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/theme.dart';

class SmartDeviceCard extends StatelessWidget {
  final String name;
  final bool isOn;
  final bool isScheduleActive;
  final String? startTime;
  final String? endTime;
  final VoidCallback onToggle;
  final VoidCallback onScheduleToggle;
  final VoidCallback onSetSchedule;

  const SmartDeviceCard({
    super.key,
    required this.name,
    required this.isOn,
    required this.isScheduleActive,
    this.startTime,
    this.endTime,
    required this.onToggle,
    required this.onScheduleToggle,
    required this.onSetSchedule,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasSchedule = startTime != null && endTime != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.slateCard,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header: Icon + Name + Status
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.slateBlack,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.cyberCyan.withOpacity(0.2)),
                ),
                child: Icon(
                  Icons.lightbulb_circle,
                  color: isOn ? AppTheme.cyberCyan : Colors.white24,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isOn ? AppTheme.cyberCyan : Colors.white24,
                            boxShadow: isOn ? [
                              BoxShadow(color: AppTheme.cyberCyan.withOpacity(0.5), blurRadius: 4)
                            ] : [],
                          ),
                        ).animate(target: isOn ? 1 : 0).shimmer(duration: 2.seconds),
                        const SizedBox(width: 6),
                        Text(
                          isOn ? "ACTIVE" : "STANDBY",
                          style: TextStyle(
                            fontSize: 10, 
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                            color: isOn ? AppTheme.cyberCyan : Colors.white24,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Large Switch (Tactile feel using inset shadow)
              GestureDetector(
                onTap: onToggle,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 76,
                  height: 44,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.slateBlack,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.8),
                        offset: const Offset(2, 2),
                        blurRadius: 4,
                        inset: true,
                      ),
                      BoxShadow(
                        color: Colors.white.withOpacity(0.05),
                        offset: const Offset(-2, -2),
                        blurRadius: 4,
                        inset: true,
                      ),
                    ],
                  ),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 300),
                    alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      width: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: isOn ? AppTheme.cyberGradient : null,
                        color: isOn ? null : Colors.grey[800],
                        boxShadow: isOn ? [
                          BoxShadow(color: AppTheme.cyberCyan.withOpacity(0.4), blurRadius: 10)
                        ] : [],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          const Divider(color: Colors.white10),
          const SizedBox(height: 16),
          
          // Automation Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: onSetSchedule,
                child: Row(
                  children: [
                    Icon(
                      Icons.alarm, 
                      size: 18, 
                      color: isScheduleActive ? AppTheme.cyberCyan : Colors.white30
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "AUTO SCHEDULE",
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                        ),
                        Text(
                          hasSchedule 
                            ? "$startTime - $endTime" 
                            : "Click to set time",
                          style: TextStyle(
                            fontSize: 14, 
                            color: isScheduleActive ? Colors.white : Colors.white30,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Tiny Switch for Schedule Enable/Disable
              Switch(
                value: isScheduleActive,
                onChanged: (_) => onScheduleToggle(),
                activeColor: AppTheme.cyberCyan,
                activeTrackColor: AppTheme.cyberCyan.withOpacity(0.1),
                inactiveThumbColor: Colors.grey[700],
                inactiveTrackColor: Colors.transparent,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
