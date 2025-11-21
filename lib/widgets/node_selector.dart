import 'package:flutter/material.dart';

class NodeSelector extends StatelessWidget {
  final String label;
  final String? selectedNode;
  final List<String> availableNodes;
  final Function(String?) onChanged;
  final IconData icon;

  const NodeSelector({
    Key? key,
    required this.label,
    required this.selectedNode,
    required this.availableNodes,
    required this.onChanged,
    this.icon = Icons.radio_button_checked,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFe9ecef)),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedNode,
              isExpanded: true,
              hint: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Icon(icon, size: 18, color: Colors.grey[400]),
                    const SizedBox(width: 12),
                    Text(
                      'Seleccionar $label',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
              icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF007aff)),
              onChanged: availableNodes.isEmpty ? null : onChanged,
              items: availableNodes.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        Icon(icon, size: 18, color: const Color(0xFF007aff)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _formatNodeName(value),
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  String _formatNodeName(String nodeName) {
    return nodeName
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isEmpty
            ? ''
            : word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }
}
