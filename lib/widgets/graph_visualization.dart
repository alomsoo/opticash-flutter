import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/nodo_gephi.dart';
import '../models/arista_gephi.dart';
import '../models/grafo.dart';

class GraphVisualization extends StatefulWidget {
  final Grafo grafo;
  final double width;
  final double height;

  const GraphVisualization({
    Key? key,
    required this.grafo,
    this.width = 600,
    this.height = 400,
  }) : super(key: key);

  @override
  State<GraphVisualization> createState() => _GraphVisualizationState();
}

class _GraphVisualizationState extends State<GraphVisualization> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    if (widget.grafo.nodos.isEmpty) {
      return _buildEmptyState();
    }

    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE4E7EB), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CustomPaint(
              size: Size(widget.width, widget.height),
              painter: GraphPainter(
                grafo: widget.grafo,
                scale: _scale,
              ),
            ),
          ),
          Positioned(
            bottom: 16,
            right: 16,
            child: _buildZoomControls(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE4E7EB), width: 1.5),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📊', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text(
              'No hay datos para visualizar',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Selecciona filtros para ver el grafo',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[400],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildZoomControls() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(32),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Text('➕', style: TextStyle(fontSize: 20)),
            onPressed: () {
              setState(() {
                _scale = math.min(_scale + 0.2, 2.0);
              });
            },
            splashRadius: 24,
          ),
          Container(
            height: 1,
            width: 40,
            color: const Color(0xFFE4E7EB),
          ),
          IconButton(
            icon: const Text('➖', style: TextStyle(fontSize: 20)),
            onPressed: () {
              setState(() {
                _scale = math.max(_scale - 0.2, 0.5);
              });
            },
            splashRadius: 24,
          ),
        ],
      ),
    );
  }
}

class GraphPainter extends CustomPainter {
  final Grafo grafo;
  final double scale;

  GraphPainter({required this.grafo, required this.scale});

  @override
  void paint(Canvas canvas, Size size) {
    if (grafo.nodos.isEmpty) return;
    final center = Offset(size.width / 2, size.height / 2);

    // Layout circular
    final Map<String, Offset> positions = {};
    final r = math.min(size.width, size.height) / 3;
    for (int i = 0; i < grafo.nodos.length; i++) {
      final ang = (2 * math.pi * i) / grafo.nodos.length;
      positions[grafo.nodos[i].id] = Offset(
        center.dx + r * math.cos(ang),
        center.dy + r * math.sin(ang),
      );
    }

    // Dibujar aristas
    final aristaPaint = Paint()
      ..color = const Color(0xFF007AFF).withAlpha((0.3 * 255).toInt())
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    for (var a in grafo.aristas) {
      final origen = positions[a.source];
      final destino = positions[a.target];
      if (origen == null || destino == null) continue;
      canvas.drawLine(origen, destino, aristaPaint);
      _drawArrow(canvas, origen, destino, aristaPaint);
    }

    // Dibujar nodos
    for (var n in grafo.nodos) {
      final pos = positions[n.id]!;
      final nodeRadius = 24.0 * scale;

      // Sombra del nodo
      final shadowPaint = Paint()
        ..color = const Color(0xFF007AFF).withAlpha((0.15 * 255).toInt())
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pos, nodeRadius + 4, shadowPaint);

      // Círculo del nodo
      final nodoPaint = Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF007AFF), Color(0xFF0051D5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: pos, radius: nodeRadius))
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pos, nodeRadius, nodoPaint);

      // Borde del nodo
      final borderPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(pos, nodeRadius, borderPaint);

      // Texto del nodo
      final name = n.label.isEmpty ? n.id : n.label;
      final displayText = name.length > 10 ? '${name.substring(0, 8)}...' : name;
      final textPainter = TextPainter(
        text: TextSpan(
          text: displayText,
          style: TextStyle(
            color: Colors.white,
            fontSize: 11 * scale,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(pos.dx - textPainter.width / 2, pos.dy - textPainter.height / 2),
      );
    }
  }

  void _drawArrow(Canvas canvas, Offset start, Offset end, Paint paint) {
    const arrowSize = 12.0;
    final direction = (end - start);
    final distance = direction.distance;
    if (distance == 0) return;

    final unitDirection = direction / distance;
    final arrowTip = end - unitDirection * 35;
    final perpendicular = Offset(-unitDirection.dy, unitDirection.dx);

    final arrowPoint1 =
        arrowTip - unitDirection * arrowSize + perpendicular * arrowSize / 2;
    final arrowPoint2 =
        arrowTip - unitDirection * arrowSize - perpendicular * arrowSize / 2;

    final path = Path()
      ..moveTo(arrowTip.dx, arrowTip.dy)
      ..lineTo(arrowPoint1.dx, arrowPoint1.dy)
      ..lineTo(arrowPoint2.dx, arrowPoint2.dy)
      ..close();

    final arrowPaint = Paint()
      ..color = const Color(0xFF007AFF).withAlpha((0.5 * 255).toInt())
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, arrowPaint);
  }

  @override
  bool shouldRepaint(GraphPainter oldDelegate) => true;
}
