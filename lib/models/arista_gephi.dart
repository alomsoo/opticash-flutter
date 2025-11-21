class AristaGephi {
  final String source;
  final String target;
  final String fecha;
  final String monto;
  final String concepto;
  final String tipo;
  final String empresa;

  AristaGephi({
    required this.source,
    required this.target,
    required this.fecha,
    required this.monto,
    required this.concepto,
    required this.tipo,
    required this.empresa,
  });

  // Puedes agregar este getter para obtener el número como double
  double get montoNum => double.tryParse(monto.replaceAll(',', '.')) ?? 0;
}
