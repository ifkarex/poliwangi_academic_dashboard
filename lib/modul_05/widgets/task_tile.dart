import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
  });

  final Task task;
  final ValueChanged<Task> onToggle;

  @override
  Widget build(BuildContext context) {
    final ColorScheme warna = Theme.of(context).colorScheme;

    // Menentukan warna badge prioritas
    Color warnaPrioritas;
    String teksPrioritas;
    switch (task.prioritas) {
      case 1:
        warnaPrioritas = Colors.red;
        teksPrioritas = 'Tinggi';
        break;
      case 3:
        warnaPrioritas = Colors.green;
        teksPrioritas = 'Rendah';
        break;
      default:
        warnaPrioritas = Colors.orange;
        teksPrioritas = 'Sedang';
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      child: CheckboxListTile(
        value: task.done,
        onChanged: (_) => onToggle(task), // Memicu callback ke parent screen
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: task.done ? TextDecoration.lineThrough : null,
            color: task.done ? warna.outline : warna.onSurface,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6.0),
          child: Row(
            children: <Widget>[
              // Badge Mata Kuliah
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: warna.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  task.course,
                  style: TextStyle(fontSize: 11, color: warna.onSurfaceVariant),
                ),
              ),
              const SizedBox(width: 8),
              // Badge Prioritas
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: warnaPrioritas.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  teksPrioritas,
                  style: TextStyle(
                    fontSize: 11,
                    color: warnaPrioritas,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}