import '../models/grafo.dart';
import '../models/nodo_gephi.dart';
import '../models/arista_gephi.dart';

class GrafoService {
  // Método ASÍNCRONO para no congelar la UI
  static Future<Grafo> construirGrafoAsync(
    List<NodoGephi> nodosFull,
    List<AristaGephi> aristasFull,
    String comunidad,
    {DateTime? desde, DateTime? hasta}
  ) async {
    // Ejecuta el filtrado en un microtask para liberar el UI thread
    return await Future.microtask(() {
      final aristasFiltradas = aristasFull.where((a) {
        // Filtro por comunidad
        if (comunidad != 'Elegir todas' && a.empresa != comunidad) return false;
        
        // Filtro por fecha (solo si hay fechas)
        if ((desde != null || hasta != null) && a.fecha.length >= 10) {
          final d = DateTime.tryParse(a.fecha);
          if (d == null) return false;
          if (desde != null && d.isBefore(desde)) return false;
          if (hasta != null && d.isAfter(hasta)) return false;
        }
        return true;
      }).take(20).toList(); // LIMITA A 100 para evitar lag

      // Obtener solo nodos que están en las aristas filtradas
      final nodosIds = <String>{
        ...aristasFiltradas.map((a) => a.source),
        ...aristasFiltradas.map((a) => a.target),
      };
      final nodosFiltrados = nodosFull.where((n) => nodosIds.contains(n.id)).toList();

      return Grafo(
        nodos: nodosFiltrados,
        aristas: aristasFiltradas,
        comunidad: comunidad,
      );
    });
  }
}
