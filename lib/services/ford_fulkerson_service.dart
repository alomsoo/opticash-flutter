class FordFulkersonService {
  // Cálculo simple de monto residual (capacidad_maxima - capacidad_minima)
  static double calcularMontoResidual(
    double capacidadMaxima,
    double capacidadMinima,
  ) {
    return capacidadMaxima - capacidadMinima;
  }

  // Búsqueda de cuello de botella (capacidad mínima en la ruta)
  static double buscarCuelloBotella(List<double> capacidades) {
    if (capacidades.isEmpty) return 0;
    return capacidades.reduce((a, b) => a < b ? a : b);
  }

  // Algoritmo Ford-Fulkerson simplificado para flujo máximo
  static Map<String, dynamic> fordFulkerson(
    Map<String, List<String>> grafo,
    Map<String, double> capacidades,
    String origen,
    String destino,
  ) {
    double flujoMaximo = 0;
    final List<String> ruta = [];

    final visitados = <String>{};
    _dfs(grafo, origen, destino, visitados, [], (path) {
      double minCapacidad = double.infinity;
      for (int i = 0; i < path.length - 1; i++) {
        final key = '${path[i]}-${path[i + 1]}';
        if (capacidades.containsKey(key)) {
          minCapacidad = minCapacidad < capacidades[key]! 
              ? minCapacidad 
              : capacidades[key]!;
        }
      }
      if (minCapacidad < double.infinity) {
        flujoMaximo = minCapacidad;
        ruta.addAll(path);
      }
    });

    return {
      'flujoMaximo': flujoMaximo,
      'ruta': ruta,
    };
  }

  static void _dfs(
    Map<String, List<String>> grafo,
    String actual,
    String destino,
    Set<String> visitados,
    List<String> camino,
    Function(List<String>) callback,
  ) {
    visitados.add(actual);
    camino.add(actual);

    if (actual == destino) {
      callback(List.from(camino));
    } else {
      for (String vecino in grafo[actual] ?? []) {
        if (!visitados.contains(vecino)) {
          _dfs(grafo, vecino, destino, visitados, camino, callback);
        }
      }
    }

    camino.removeLast();
    visitados.remove(actual);
  }
}
