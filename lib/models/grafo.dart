import 'nodo_gephi.dart';
import 'arista_gephi.dart';

class Grafo {
  final List<NodoGephi> nodos;
  final List<AristaGephi> aristas;
  final String comunidad;

  Grafo({
    required this.nodos,
    required this.aristas,
    required this.comunidad,
  });
}
