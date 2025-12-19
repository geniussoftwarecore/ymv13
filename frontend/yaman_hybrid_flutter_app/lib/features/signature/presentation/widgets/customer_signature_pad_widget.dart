import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';

class CustomerSignaturePadWidget extends StatefulWidget {
  final Function(Uint8List) onSignatureData;
  final VoidCallback onClear;
  final double height;
  final String title;

  const CustomerSignaturePadWidget({
    super.key,
    required this.onSignatureData,
    required this.onClear,
    this.height = 250,
    this.title = 'Sign here',
  });

  @override
  State<CustomerSignaturePadWidget> createState() => CustomerSignaturePadWidgetState();
}

class CustomerSignaturePadWidgetState extends State<CustomerSignaturePadWidget> {
  late ui.PictureRecorder _recorder;
  late Canvas _canvas;
  final List<Offset?> _points = [];
  bool _isEmpty = true;

  @override
  void initState() {
    super.initState();
    _initializePad();
  }

  void _initializePad() {
    _recorder = ui.PictureRecorder();
    _canvas = Canvas(_recorder);
    _points.clear();
    _isEmpty = true;
  }

  Future<Uint8List> _getSignatureData() async {
    final size = 400.0;
    _recorder = ui.PictureRecorder();
    _canvas = Canvas(_recorder);

    _canvas.drawRect(
      Rect.fromLTWH(0, 0, size, widget.height),
      Paint()..color = Colors.white,
    );

    for (int i = 0; i < _points.length - 1; i++) {
      if (_points[i] != null && _points[i + 1] != null) {
        final paint = Paint()
          ..color = Colors.black
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

        _canvas.drawLine(_points[i]!, _points[i + 1]!, paint);
      } else if (_points[i] != null && _points[i + 1] == null) {
        final paint = Paint()
          ..color = Colors.black
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round;

        _canvas.drawPoints(
          ui.PointMode.points,
          [_points[i]!],
          paint,
        );
      }
    }

    final picture = _recorder.endRecording();
    final image = await picture.toImage(size.toInt(), widget.height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  void _handlePanStart(DragStartDetails details) {
    setState(() {
      _points.add(details.localPosition);
    });
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    setState(() {
      _points.add(details.localPosition);
      if (_isEmpty && _points.length > 1) {
        _isEmpty = false;
      }
    });
  }

  void _handlePanEnd(DragEndDetails details) {
    setState(() {
      _points.add(null);
    });
  }

  void _clearSignature() {
    setState(() {
      _initializePad();
    });
    widget.onClear();
  }

  Future<void> _saveSignature() async {
    if (_isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please provide a signature')),
        );
      }
      return;
    }

    final signatureData = await _getSignatureData();
    widget.onSignatureData(signatureData);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              widget.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(6),
              color: Colors.grey[50],
            ),
            child: GestureDetector(
              onPanStart: _handlePanStart,
              onPanUpdate: _handlePanUpdate,
              onPanEnd: _handlePanEnd,
              child: CustomPaint(
                painter: _SignaturePainter(_points),
                size: Size(double.infinity, widget.height),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton.icon(
                  onPressed: _clearSignature,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Clear'),
                ),
                ElevatedButton.icon(
                  onPressed: _isEmpty ? null : _saveSignature,
                  icon: const Icon(Icons.check),
                  label: const Text('Save Signature'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  final List<Offset?> points;

  _SignaturePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      } else if (points[i] != null && points[i + 1] == null) {
        canvas.drawPoints(ui.PointMode.points, [points[i]!], paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SignaturePainter oldDelegate) => true;
}
