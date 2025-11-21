import 'package:flutter/material.dart';

class ResultPanel extends StatelessWidget {
  final String? resultado;
  final String title;
  final IconData icon;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;

  const ResultPanel({
    Key? key,
    required this.resultado,
    this.title = 'Resultado',
    this.icon = Icons.check_circle,
    this.backgroundColor = const Color(0xFFF0F9FF),
    this.borderColor = const Color(0xFFBFDBFE),
    this.textColor = const Color(0xFF007aff),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (resultado == null || resultado!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: textColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            resultado!,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: textColor,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
