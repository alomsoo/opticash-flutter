import 'package:flutter/material.dart';
import '../models/nodo_gephi.dart';
import '../models/arista_gephi.dart';
import '../models/grafo.dart';
import '../services/csv_service.dart';
import '../services/grafo_service.dart';
import '../widgets/filter_panel.dart';
import '../widgets/dynamic_panel.dart';

class GrafoScreen extends StatefulWidget {
  const GrafoScreen({Key? key}) : super(key: key);

  @override
  State<GrafoScreen> createState() => _GrafoScreenState();
}

class _GrafoScreenState extends State<GrafoScreen> {
  List<NodoGephi> allNodos = [];
  List<AristaGephi> allAristas = [];
  DateTime? fechaDesde;
  DateTime? fechaHasta;
  String comunidadSeleccionada = 'Elegir todas';
  bool cargando = true;
  bool filtrando = false;
  Grafo? grafoFiltrado;

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    final nodos = await CsvService.cargarNodos();
    final aristas = await CsvService.cargarAristas();

    print('🔵 Nodos cargados: ${nodos.length}');
    print('🔴 Aristas cargadas: ${aristas.length}');

    setState(() {
      allNodos = nodos;
      allAristas = aristas;
      cargando = false;
    });
    // Carga inicial del grafo
    await _aplicarFiltros();
  }

  // Método que filtra ASÍNCRONAMENTE para no congelar la UI
  Future<void> _aplicarFiltros() async {
  setState(() => filtrando = true);
  
  print('⏳ Iniciando filtrado...');
  final inicio = DateTime.now();
  
  final grafo = await GrafoService.construirGrafoAsync(
    allNodos, allAristas, comunidadSeleccionada,
    desde: fechaDesde, hasta: fechaHasta,
  );
  
  final duracion = DateTime.now().difference(inicio);
  print('✅ Filtrado completado en ${duracion.inMilliseconds}ms');
  print('📊 Aristas filtradas: ${grafo.aristas.length}');
  
  setState(() {
    grafoFiltrado = grafo;
    filtrando = false;
  });
}

  void _onFilterChanged(DateTime? desde, DateTime? hasta, String comunidad) {
    setState(() {
      fechaDesde = desde;
      fechaHasta = hasta;
      comunidadSeleccionada = comunidad;
    });
    _aplicarFiltros(); // Aplica filtros de forma asíncrona
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF007AFF), Color(0xFF0051D5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text('📊', style: TextStyle(fontSize: 24)),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'OptiCash Grafos',
              style: TextStyle(
                color: Color(0xFF1A1D1F),
                fontWeight: FontWeight.w700,
                fontSize: 22,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : filtrando
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Filtrando datos...',
                          style: TextStyle(fontSize: 16)),
                    ],
                  ),
                )
              : grafoFiltrado == null
                  ? const Center(child: Text('No hay datos disponibles'))
                  : SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          FilterPanel(onFilterChanged: _onFilterChanged),
                          const SizedBox(height: 20),
                          DynamicPanel(
                            comunidadSeleccionada: comunidadSeleccionada,
                            aristas: grafoFiltrado!.aristas,
                          ),
                          const SizedBox(height: 20),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildStatsPanel(grafoFiltrado!),
                                const SizedBox(height: 40),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
    );
  }

  Widget _buildStatsPanel(Grafo grafo) {
    final totalMonto = grafo.aristas.fold<double>(
      0,
      (sum, a) => sum + (double.tryParse(a.monto.replaceAll(',', '.')) ?? 0),
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFF9500).withOpacity(0.08),
            const Color(0xFFFF9500).withOpacity(0.04),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFFF9500).withOpacity(0.2),
          width: 1.2,
        ),
      ),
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
                    colors: [Color(0xFFFF9500), Color(0xFFFF8C00)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text('💹', style: TextStyle(fontSize: 20)),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Resumen Financiero',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1D1F),
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildFinancialCard(
                  title: 'Monto Total',
                  value: '\$${totalMonto.toStringAsFixed(2)}',
                  emoji: '💰',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF007AFF), Color(0xFF0051D5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildFinancialCard(
                  title: 'Aristas Filtradas',
                  value: '${grafo.aristas.length}',
                  emoji: '🔗',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF34C759), Color(0xFF28A745)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialCard({
    required String title,
    required String value,
    required String emoji,
    required LinearGradient gradient,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            gradient.colors.first.withOpacity(0.1),
            gradient.colors.last.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: gradient.colors.first.withOpacity(0.2),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: gradient.colors.first,
            ),
          ),
        ],
      ),
    );
  }
}
