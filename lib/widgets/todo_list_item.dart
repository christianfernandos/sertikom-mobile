import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/todo_model.dart';

class TodoListItem extends StatelessWidget {
  final Todo todo;
  final VoidCallback? onTap;
  final ValueChanged<bool?>? onToggleSelesai;

  const TodoListItem({
    super.key,
    required this.todo,
    this.onTap,
    this.onToggleSelesai,
  });

  Color get _accent => todo.kategori == 'penting'
      ? Colors.red.shade700
      : Colors.green.shade700;

  @override
  Widget build(BuildContext context) {
    final due = todo.tanggalJatuhTempo;

    String dueLabel;
    try {
      // Storage format: yyyy-MM-dd
      final parsed = DateTime.parse(due);
      dueLabel = DateFormat('d MMM yyyy', 'id_ID').format(parsed);
    } catch (_) {
      dueLabel = due;
    }

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Card(
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.shade200),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Checkbox + status.
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Transform.scale(
                  scale: 1.05,
                  child: Checkbox(
                    value: todo.isSelesai,
                    onChanged: onToggleSelesai,
                    activeColor: _accent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Konten.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badge kategori.
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _accent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.fromBorderSide(
                          BorderSide(color: _accent.withOpacity(0.22)),
                        ),
                      ),
                      child: Text(
                        todo.kategori.toUpperCase(),
                        style: TextStyle(
                          color: _accent,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    Text(
                      todo.judul,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        decoration:
                            todo.isSelesai ? TextDecoration.lineThrough : null,
                        color: todo.isSelesai
                            ? Colors.grey.shade600
                            : Colors.grey.shade900,
                      ),
                    ),

                    if ((todo.deskripsi ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        todo.deskripsi!.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          height: 1.25,
                        ),
                      ),
                    ],

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 16,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Jatuh tempo: $dueLabel',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (todo.isSelesai) ...[
                          const SizedBox(width: 8),
                          Icon(
                            Icons.verified_rounded,
                            size: 18,
                            color: Colors.green.shade700,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Aksen garis tipis kanan.
              Container(
                width: 6,
                margin: const EdgeInsets.only(left: 10, top: 6, bottom: 6),
                decoration: BoxDecoration(
                  color: _accent.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
