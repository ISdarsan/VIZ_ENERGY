import 'package:flutter/material.dart' hide BoxDecoration, BoxShadow;
import 'package:flutter_inset_shadow/flutter_inset_shadow.dart';
import '../core/theme.dart';

class NeumorphicToggle extends StatelessWidget {
  final bool isOn;
  final ValueChanged<bool> onChanged;
  final String label;

  const NeumorphicToggle({
    super.key,
    required this.isOn,
    required this.onChanged,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!isOn),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 70,
            height: 100,
            decoration: BoxDecoration(
              color: AppTheme.slateBlack,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  offset: const Offset(5, 5),
                  blurRadius: 10,
                  inset: isOn,
                ),
                BoxShadow(
                  color: Colors.white.withOpacity(0.05),
                  offset: const Offset(-5, -5),
                  blurRadius: 10,
                  inset: isOn,
                ),
              ],
            ),
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  top: isOn ? 10 : 50,
                  left: 10,
                  right: 10,
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isOn 
                          ? [AppTheme.cyberCyan, AppTheme.royalPurple]
                          : [Colors.grey.shade800, Colors.grey.shade900],
                      ),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: isOn ? [
                        BoxShadow(
                          color: AppTheme.cyberCyan.withOpacity(0.5),
                          blurRadius: 15,
                        )
                      ] : [],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              color: isOn ? AppTheme.cyberCyan : Colors.white.withOpacity(0.5),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
