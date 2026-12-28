import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import '../models/province.dart';
import '../services/api_service.dart';

class ProvinceListScreen extends StatefulWidget {
  const ProvinceListScreen({super.key, this.apiService});

  final ApiService? apiService;

  @override
  State<ProvinceListScreen> createState() => _ProvinceListScreenState();
}

class _ProvinceListScreenState extends State<ProvinceListScreen> {
  late final ApiService _api;
  late final bool _ownsApiService;

  List<Province> _provinces = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _ownsApiService = widget.apiService == null;
    _api = widget.apiService ?? ApiService();
    _loadProvinces();
  }

  @override
  void dispose() {
    if (_ownsApiService) _api.dispose();
    super.dispose();
  }

  Future<void> _loadProvinces() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final provinces = await _api.fetchProvinces();
      if (!mounted) return;
      setState(() {
        _provinces = provinces;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  void _showProvinceJson(Province province) {
    final prettyJson = const JsonEncoder.withIndent('  ')
        .convert(province.rawData);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(province.name),
        content: SingleChildScrollView(
          child: Container(
            width: double.maxFinite,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: SelectableText(
              prettyJson,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: Color(0xFF38BDF8),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showHttpLogsSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) {
        final logs = _api.logs;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          maxChildSize: 0.9,
          builder: (_, scrollController) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'HTTP Activity Inspector (${logs.length})',
                      style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    if (logs.isNotEmpty)
                      TextButton.icon(
                        onPressed: () {
                          setState(_api.clearLogs);
                          Navigator.of(ctx).pop();
                        },
                        icon: const Icon(Icons.delete_sweep, size: 18),
                        label: const Text('Bersihkan'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: logs.isEmpty
                      ? const Center(child: Text('Belum ada request GET.'))
                      : ListView.separated(
                          controller: scrollController,
                          itemCount: logs.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, index) {
                            final log = logs[index];
                            final statusColor = log.isError
                                ? Colors.red.shade700
                                : Colors.green.shade700;
                            return Card(
                              elevation: 0,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const _GetBadge(),
                                        const SizedBox(width: 8),
                                        Chip(
                                          label: Text('${log.statusCode}'),
                                          backgroundColor: statusColor,
                                          labelStyle: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text('${log.durationMs} ms'),
                                      ],
                                    ),
                                    SelectableText(
                                      log.url,
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      log.previewBody,
                                      maxLines: 5,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Provinsi Indonesia'),
        actions: [
          IconButton(
            tooltip: 'HTTP Activity Log',
            onPressed: _showHttpLogsSheet,
            icon: Badge(
              isLabelVisible: _api.logs.isNotEmpty,
              label: Text('${_api.logs.length}'),
              child: const Icon(Icons.terminal),
            ),
          ),
          IconButton(
            tooltip: 'Refresh daftar provinsi',
            onPressed: _isLoading ? null : _loadProvinces,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: colorScheme.primaryContainer.withValues(alpha: 0.55),
            child: Row(
              children: [
                Icon(Icons.public, size: 22, color: colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Wilayah Indonesia • GET only',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        provincesEndpoint,
                        style: TextStyle(fontFamily: 'monospace', fontSize: 10),
                      ),
                      if (!_api.hasApiKey)
                        Text(
                          'API key belum diatur. Lihat README untuk cara menjalankan.',
                          style: TextStyle(color: colorScheme.error, fontSize: 12),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_isLoading) const LinearProgressIndicator(minHeight: 3),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 14),
            Text('Mengambil daftar provinsi via GET...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wifi_off_rounded,
                  size: 56, color: Theme.of(context).colorScheme.error),
              const SizedBox(height: 12),
              Text(
                'Gagal Memuat Provinsi',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _loadProvinces,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_provinces.isEmpty) {
      return const Center(child: Text('API tidak mengembalikan data provinsi.'));
    }

    return RefreshIndicator(
      onRefresh: _loadProvinces,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        itemCount: _provinces.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (_, index) {
          final province = _provinces[index];
          return Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: Theme.of(context)
                    .colorScheme
                    .outlineVariant
                    .withValues(alpha: 0.7),
              ),
            ),
            child: ListTile(
              onTap: () => _showProvinceJson(province),
              leading: CircleAvatar(
                backgroundColor:
                    Theme.of(context).colorScheme.secondaryContainer,
                child: Text(
                  province.code,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                province.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: province.alternateName.isEmpty
                  ? Text('Kode wilayah: ${province.code}')
                  : Text('${province.alternateName} • Kode ${province.code}'),
              trailing: const Icon(Icons.chevron_right),
            ),
          );
        },
      ),
    );
  }
}

class _GetBadge extends StatelessWidget {
  const _GetBadge();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.green.shade700.withValues(alpha: 0.14),
          border: Border.all(color: Colors.green.shade700),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'GET',
          style: TextStyle(
            color: Colors.green.shade700,
            fontFamily: 'monospace',
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      );
}
