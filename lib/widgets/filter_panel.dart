import 'package:flutter/material.dart';
import 'liquid_glass_container.dart';
import '../utils/theme.dart';

class FilterPanel extends StatefulWidget {
  final Function(DateTime?, DateTime?, String) onFilterChanged;

  const FilterPanel({
    Key? key,
    required this.onFilterChanged,
  }) : super(key: key);

  @override
  State<FilterPanel> createState() => _FilterPanelState();
}

class _FilterPanelState extends State<FilterPanel> {
  DateTime? fechaDesde;
  DateTime? fechaHasta;
  String comunidadSeleccionada = 'Comunidad Operativa principal';

  final List<String> comunidades = [
    'Comunidad Operativa principal',
    'Comunidad Operativa Secundaria',
    'Comunidad Operativa Terciaria',
    'Elegir todas',
  ];

  Future<void> _selectDate(bool isFrom) async {
    // Determina la fecha inicial basándose en el contexto
    DateTime initialDate;

    if (isFrom && fechaDesde != null) {
      initialDate = fechaDesde!;
    } else if (!isFrom && fechaHasta != null) {
      initialDate = fechaHasta!;
    } else {
      // Si no hay fecha seleccionada, usa una fecha válida dentro del rango
      initialDate = DateTime(2024, 6, 1); // Fecha en medio del rango
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime(2025, 12, 31), // 🔥 CAMBIADO: Ahora incluye todo 2025
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: appleBlue,
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isFrom) {
          fechaDesde = picked;
        } else {
          fechaHasta = picked;
        }
        widget.onFilterChanged(
          fechaDesde,
          fechaHasta,
          comunidadSeleccionada,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LiquidGlassContainer(
      margin: const EdgeInsets.all(20),
      opacity: 0.2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: appleBlueGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text(
                    '⚙️',
                    style: TextStyle(fontSize: 20),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              const Text(
                'Filtrado de Grafos Financieros',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: _buildDateField(
                  'Desde',
                  fechaDesde,
                  () => _selectDate(true),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildDateField(
                  'Hasta',
                  fechaHasta,
                  () => _selectDate(false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildCommunitySelector(),
        ],
      ),
    );
  }

  Widget _buildDateField(
    String label,
    DateTime? date,
    VoidCallback onTap,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: textGray,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderLight, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(8),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                const Text(
                  '📅',
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(width: 12),
                Text(
                  date != null
                      ? '${date.day}/${date.month}/${date.year}'
                      : 'Seleccionar',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: date != null ? textDark : textGray,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCommunitySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Comunidad',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: textGray,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderLight, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(8),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: comunidadSeleccionada,
              isExpanded: true,
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    comunidadSeleccionada = newValue;
                    widget.onFilterChanged(
                      fechaDesde,
                      fechaHasta,
                      comunidadSeleccionada,
                    );
                  });
                }
              },
              items: comunidades.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Row(
                    children: [
                      Text(
                        value == 'Elegir todas' ? '📋' : '🏦',
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          value,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
