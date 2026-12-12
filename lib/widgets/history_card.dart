import 'package:flutter/material.dart';

import '../models/history_model.dart';

class HistoryCard extends StatelessWidget {
  final HistoryModel history;
  final VoidCallback onTap;

  const HistoryCard({super.key, required this.history, required this.onTap});

  static const Color purple = Color(0xFF7952D6);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: history.hasValidId ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: purple.withValues(alpha: 0.12),
                child: const Icon(Icons.history, color: purple),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      history.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    if (history.description != '-' &&
                        history.description != history.title)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          history.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                    const SizedBox(height: 6),

                    Text(
                      history.formattedDate,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),

                    if (history.activity != '-')
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'Aktivitas: ${history.activity}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),

                    const SizedBox(height: 8),

                    Text(
                      history.hasValidId
                          ? 'Lihat Detail'
                          : 'ID riwayat tidak tersedia',
                      style: TextStyle(
                        color: history.hasValidId ? purple : Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              if (history.hasValidId)
                const Icon(Icons.chevron_right, color: purple),
            ],
          ),
        ),
      ),
    );
  }
}
