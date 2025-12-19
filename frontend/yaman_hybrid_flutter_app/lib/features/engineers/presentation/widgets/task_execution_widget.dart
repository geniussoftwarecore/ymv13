import 'package:flutter/material.dart';
import 'dart:async';

class TaskExecutionWidget extends StatefulWidget {
  final bool taskStarted;
  final int estimatedMinutes;
  final int elapsedMinutes;
  final String executionNotes;
  final Function(String) onNotesChanged;
  final Function() onStartTask;
  final bool isLoading;

  const TaskExecutionWidget({
    super.key,
    required this.taskStarted,
    required this.estimatedMinutes,
    required this.elapsedMinutes,
    required this.executionNotes,
    required this.onNotesChanged,
    required this.onStartTask,
    this.isLoading = false,
  });

  @override
  State<TaskExecutionWidget> createState() => _TaskExecutionWidgetState();
}

class _TaskExecutionWidgetState extends State<TaskExecutionWidget> {
  late Timer _timer;
  late int _currentElapsed;
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _currentElapsed = widget.elapsedMinutes;
    _notesController = TextEditingController(text: widget.executionNotes);
    if (widget.taskStarted) {
      _startTimer();
    }
  }

  @override
  void didUpdateWidget(TaskExecutionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.executionNotes != widget.executionNotes) {
      _notesController.text = widget.executionNotes;
    }
    if (!oldWidget.taskStarted && widget.taskStarted) {
      _startTimer();
    } else if (oldWidget.taskStarted && !widget.taskStarted) {
      _timer.cancel();
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _currentElapsed = widget.elapsedMinutes + (timer.tick ~/ 60);
        });
      }
    });
  }

  @override
  void dispose() {
    if (widget.taskStarted) {
      _timer.cancel();
    }
    _notesController.dispose();
    super.dispose();
  }

  String _formatTime(int minutes) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final timeOverEstimate = _currentElapsed > widget.estimatedMinutes;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.work_outline, color: Color(0xFF10B981)),
              const SizedBox(width: 12),
              const Text(
                'تنفيذ المهمة',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: widget.taskStarted
                      ? const Color(0xFF10B981).withValues(alpha: 0.1)
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.taskStarted ? 'قيد التنفيذ' : 'معلق',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: widget.taskStarted
                        ? const Color(0xFF10B981)
                        : Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (!widget.taskStarted) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: widget.isLoading ? null : widget.onStartTask,
                icon: const Icon(Icons.play_arrow),
                label: const Text('بدء المهمة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  const Text(
                    'الوقت المنقضي',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatTime(_currentElapsed),
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: timeOverEstimate
                          ? Colors.orange
                          : const Color(0xFF10B981),
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'المقدّر: ${_formatTime(widget.estimatedMinutes)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'ملاحظات التنفيذ',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              maxLines: 4,
              minLines: 3,
              onChanged: widget.onNotesChanged,
              decoration: InputDecoration(
                hintText: 'أضف ملاحظاتك حول العمل المنجز...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
