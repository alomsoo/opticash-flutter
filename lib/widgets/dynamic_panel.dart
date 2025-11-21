import 'package:flutter/material.dart';
import '../models/arista_gephi.dart';
import '../services/grafo_service.dart';
import '../models/nodo_gephi.dart';
import '../models/grafo.dart';
import '../widgets/liquid_glass_container.dart';
import '../utils/theme.dart';

class DynamicPanel extends StatefulWidget {
  final String comunidadSeleccionada;
  final List<AristaGephi> aristas;

  const DynamicPanel({
    Key? key,
    required this.comunidadSeleccionada,
    required this.aristas,
  }) : super(key: key);

  @override
  State<DynamicPanel> createState() => _DynamicPanelState();
}

class _DynamicPanelState extends State<DynamicPanel> {
  String? resultado;
  String? nodoOrigen;
  String? nodoDestino;

  List<String> get nodosDisponibles {
    final nodos = <String>{};
    for (var a in widget.aristas) {
      nodos.add(a.source);
      nodos.add(a.target);
    }
    return nodos.toList()..sort();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.aristas.isEmpty) {
      return LiquidGlassContainer(
        margin: const EdgeInsets.all(20),
        opacity: 0.2,
        child: Center(
          child: Column(
            children: [
              const Text('ℹ️', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              Text(
                'No hay transacciones con los filtros seleccionados',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (widget.comunidadSeleccionada == 'Elegir todas') {
      return _buildAllCommunitiesView();
    } else {
      return _buildCommunityView();
    }
  }

  Widget _buildCommunityView() {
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
                  child: Text('🏧', style: TextStyle(fontSize: 20)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  widget.comunidadSeleccionada,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: textDark,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Opciones de flujo',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: textGray,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildGlassButton(
                  label: 'Monto total CSV',
                  emoji: '📊',
                  gradient: appleBlueGradient,
                  onPressed: () => _calcularMontoTotal(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildGlassButton(
                  label: 'Nodos conectados',
                  emoji: '⚠️',
                  gradient: appleRedGradient,
                  onPressed: () => _calcularNodosConectados(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (resultado != null) _buildResultBox(resultado!),
        ],
      ),
    );
  }

  Widget _buildAllCommunitiesView() {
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
                  gradient: const LinearGradient(
                    colors: [appleGreen, Color(0xFF28A745)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text('💰', style: TextStyle(fontSize: 20)),
                ),
              ),
              const SizedBox(width: 16),
              const Text(
                'Depositar efectivo a proveedor',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildNodeSelector(
                  'Nodo de Origen',
                  nodoOrigen,
                  (value) => setState(() => nodoOrigen = value),
                  '🔵',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildNodeSelector(
                  'Nodo de Destino',
                  nodoDestino,
                  (value) => setState(() => nodoDestino = value),
                  '🚩',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildGlassButton(
            label: 'Buscar Ruta',
            emoji: '▶️',
            gradient: const LinearGradient(
              colors: [appleGreen, Color(0xFF28A745)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            isFullWidth: true,
            onPressed: nodoOrigen != null && nodoDestino != null
                ? () => _calcularRutaMasSegura()
                : null,
          ),
          const SizedBox(height: 24),
          if (resultado != null) _buildResultBox(resultado!),
        ],
      ),
    );
  }

  Widget _buildGlassButton({
    required String label,
    required String emoji,
    required LinearGradient gradient,
    required VoidCallback? onPressed,
    bool isFullWidth = false,
  }) {
    final isDisabled = onPressed == null;

    return Container(
      width: isFullWidth ? double.infinity : null,
      height: 54,
      decoration: BoxDecoration(
        gradient: isDisabled ? null : gradient,
        color: isDisabled ? Colors.grey[300] : null,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDisabled
            ? null
            : [
                BoxShadow(
                  color: gradient.colors.first.withAlpha(77),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNodeSelector(
    String label,
    String? selected,
    Function(String) onChanged,
    String emoji,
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
              value: selected,
              isExpanded: true,
              hint: Row(
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 12),
                  Text(
                    'Seleccionar',
                    style: TextStyle(fontSize: 15, color: Colors.grey[500]),
                  ),
                ],
              ),
              onChanged: nodosDisponibles.isEmpty
                  ? null
                  : (String? newValue) {
                      if (newValue != null) {
                        onChanged(newValue);
                      }
                    },
              items: nodosDisponibles.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Row(
                    children: [
                      Text(emoji, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 12),
                      Text(
                        value.replaceAll('_', ' '),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: textDark,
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

  Widget _buildResultBox(String text) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            appleBlue.withOpacity(0.1),
            applePurple.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: appleBlue.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: appleBlue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Text('✓', style: TextStyle(color: Colors.white, fontSize: 20)),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Resultado',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: appleBlue,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            text,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: textDark,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  void _calcularMontoTotal() {
    if (widget.aristas.isEmpty) {
      setState(() => resultado = 'No hay datos disponibles');
      return;
    }

    double total = widget.aristas.fold<double>(
        0, (sum, t) => sum + (double.tryParse(t.monto.replaceAll(',', '.')) ?? 0));
    setState(() => resultado = 'Monto Total CSV:\n\n\$${total.toStringAsFixed(2)}');
  }

  void _calcularNodosConectados() {
    final nodos = nodosDisponibles.length;
    setState(() => resultado = 'Nodos únicos conectados:\n$nodos');
  }

  // CORREGIDO: Ahora usa el método asíncrono
  Future<void> _calcularRutaMasSegura() async {
    if (nodoOrigen == null || nodoDestino == null) return;
    
    // Crear nodos temporales a partir de las aristas
    final nodosTemp = widget.aristas
        .expand((a) => [a.source, a.target])
        .toSet()
        .map((id) => NodoGephi(id: id, label: id, grupo: '', tipo: ''))
        .toList();
    
    // Usar el método asíncrono construirGrafoAsync
    final grafo = await GrafoService.construirGrafoAsync(
      nodosTemp,
      widget.aristas,
      widget.comunidadSeleccionada,
    );
    
    final ruta = encontrarRuta(grafo, nodoOrigen!, nodoDestino!);

    if (ruta.isEmpty) {
      setState(() {
        resultado = 'No se encontró ruta disponible entre\n$nodoOrigen y $nodoDestino';
      });
    } else {
      final rutaFormateada = ruta
          .map((n) => n.replaceAll('_', ' ').toUpperCase())
          .toList();
      final rutaTexto = rutaFormateada.join('\n     ↓\n');

      setState(() {
        resultado = rutaTexto;
      });
    }
  }

  // BFS para rutas (adaptado a AristaGephi)
  List<String> encontrarRuta(Grafo grafo, String origen, String destino) {
    final visitados = <String>{};
    final padres = <String, String?>{};
    final cola = <String>[origen];
    visitados.add(origen);

    while (cola.isNotEmpty) {
      final actual = cola.removeAt(0);
      if (actual == destino) break;

      for (var arista in grafo.aristas) {
        if (arista.source == actual && !visitados.contains(arista.target)) {
          visitados.add(arista.target);
          padres[arista.target] = actual;
          cola.add(arista.target);
        }
      }
    }

    final ruta = <String>[];
    String? actual = destino;
    while (actual != null) {
      ruta.insert(0, actual);
      actual = padres[actual];
    }

    return ruta.isEmpty || ruta.first != origen ? [] : ruta;
  }
}
