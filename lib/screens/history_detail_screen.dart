import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/history_model.dart';
import '../viewmodels/history_detail_viewmodel.dart';

class HistoryDetailScreen extends StatelessWidget {
  final int historyId;

  const HistoryDetailScreen({super.key, required this.historyId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HistoryDetailViewModel()..fetchDetail(historyId),
      child: _HistoryDetailView(historyId: historyId),
    );
  }
}

class _HistoryDetailView extends StatelessWidget {
  final int historyId;

  const _HistoryDetailView({required this.historyId});

  static const Color purple = Color(0xFF7952D6);

  Widget buildInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: purple,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 5),

          SelectableText(value, style: const TextStyle(fontSize: 15)),
        ],
      ),
    );
  }

  Widget buildDetail(HistoryModel history, HistoryDetailViewModel viewModel) {
    return RefreshIndicator(
      color: purple,
      onRefresh: () => viewModel.fetchDetail(historyId),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 35,
                    backgroundColor: Color(0xFFF1EDF8),
                    child: Icon(Icons.history, color: purple, size: 35),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    history.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    history.formattedDate,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          Card(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informasi Riwayat',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),

                  const Divider(height: 26),

                  buildInfo('ID Riwayat', '${history.id ?? historyId}'),

                  buildInfo('Judul Aktivitas', history.title),

                  if (history.activity != '-')
                    buildInfo('Jenis Aktivitas', history.activity),

                  if (history.description != '-')
                    buildInfo('Deskripsi', history.description),

                  buildInfo('Tanggal dan Waktu', history.formattedDate),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildError(HistoryDetailViewModel viewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),

            const SizedBox(height: 14),

            const Text(
              'Gagal memuat detail riwayat',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),

            const SizedBox(height: 8),

            Text(
              viewModel.errorMessage ?? 'Detail riwayat tidak tersedia',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed: () => viewModel.fetchDetail(historyId),
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HistoryDetailViewModel>();

    final history = viewModel.history;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),

      appBar: AppBar(
        title: const Text('Detail Riwayat'),
        backgroundColor: purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Refresh detail',
            onPressed: viewModel.isLoading
                ? null
                : () => viewModel.fetchDetail(historyId),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: viewModel.isLoading
          ? const Center(child: CircularProgressIndicator(color: purple))
          : viewModel.errorMessage != null || history == null
          ? buildError(viewModel)
          : buildDetail(history, viewModel),
    );
  }
}
