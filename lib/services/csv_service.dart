import 'package:flutter/services.dart';
import 'package:csv/csv.dart';
import '../models/nodo_gephi.dart';
import '../models/arista_gephi.dart';

class CsvService {
  static Future<List<NodoGephi>> cargarNodos() async {
    final raw = await rootBundle.loadString('assets/nodos_gephi.csv');
    final rows = const CsvToListConverter().convert(raw, eol: '\n');
    return rows.skip(1).where((r) => r.length >= 4).map((r) => NodoGephi(
      id: '${r[0]}',
      label: '${r[1]}',
      grupo: '${r[2]}',
      tipo: '${r[3]}',
    )).toList();
  }

  static Future<List<AristaGephi>> cargarAristas() async {
    final raw = await rootBundle.loadString('assets/aristas_gephi.csv');
    final rows = const CsvToListConverter().convert(raw, eol: '\n');
    
    // LIMITA A LAS PRIMERAS 200 FILAS PARA EVITAR LAG
    return rows
        .skip(1)
        .take(20) // SOLO CARGA 200 ARISTAS
        .where((r) => r.length >= 7)
        .map((r) => AristaGephi(
          source: '${r[0]}',
          target: '${r[1]}',
          fecha: '${r[2]}',
          monto: '${r[3]}',
          concepto: '${r[4]}',
          tipo: '${r[5]}',
          empresa: '${r[6]}',
        ))
        .toList();
  }
}
