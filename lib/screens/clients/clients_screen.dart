import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/client.dart';
import '../../widgets/currency_text.dart';

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  final _api = ApiService();
  final _searchController = TextEditingController();
  List<Client> _clients = [];
  List<Client> _filtered = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadClients();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadClients() async {
    setState(() => _loading = true);
    try {
      final data = await _api.getClients();
      if (!mounted) return;
      setState(() {
        _clients = data.map((j) => Client.fromJson(j)).toList();
        _filtered = _clients;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  void _applySearch() {
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) {
      _filtered = _clients;
    } else {
      _filtered = _clients
          .where((c) =>
              c.name.toLowerCase().contains(query) || c.phone.contains(query))
          .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                  color: cs.primary, strokeWidth: 2.5))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() => _applySearch()),
                    decoration: InputDecoration(
                      hintText: 'Buscar por nombre o teléfono...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 20),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _applySearch());
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                Expanded(
                  child: _filtered.isEmpty
                      ? _buildEmptyState(cs)
                      : RefreshIndicator(
                          onRefresh: _loadClients,
                          color: cs.primary,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: _filtered.length,
                            itemBuilder: (context, index) {
                              final client = _filtered[index];
                              final hasBalance = client.balance > 0;
                              final colors = [
                                const Color(0xFF0D9488),
                                const Color(0xFF7C3AED),
                                const Color(0xFFD97706),
                                const Color(0xFF2563EB),
                                const Color(0xFFDC2626),
                                const Color(0xFF059669),
                              ];
                              final color = colors[index % colors.length];

                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  leading: Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          color,
                                          color.withOpacity(0.7),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Center(
                                      child: Text(
                                        client.name[0].toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    client.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                  ),
                                  subtitle: Text(
                                    client.phone,
                                    style: TextStyle(
                                      color: cs.onSurface.withOpacity(0.5),
                                      fontSize: 13,
                                    ),
                                  ),
                                  trailing: hasBalance
                                      ? Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFEE2E2),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: CurrencyText(
                                            amount: client.balance,
                                            showSign: false,
                                            style: const TextStyle(
                                              color: Color(0xFFDC2626),
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13,
                                            ),
                                          ),
                                        )
                                      : Icon(
                                          Icons.chevron_right_rounded,
                                          color: cs.onSurface.withOpacity(0.2),
                                        ),
                                  onTap: () {
                                    Navigator.pushNamed(
                                      context,
                                      '/clients/detail',
                                      arguments: {'client_id': client.id},
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_clients',
        onPressed: () async {
          await Navigator.pushNamed(context, '/clients/new');
          _loadClients();
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nuevo'),
      ),
    );
  }

  Widget _buildEmptyState(ColorScheme cs) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cs.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.people_outline,
                size: 48,
                color: cs.primary.withOpacity(0.4),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _searchController.text.isNotEmpty
                  ? 'Sin resultados'
                  : 'No hay clientes',
              style: TextStyle(
                color: cs.onSurface.withOpacity(0.6),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _searchController.text.isNotEmpty
                  ? 'Intenta con otro término de búsqueda'
                  : 'Toca "Nuevo" para agregar tu primer cliente',
              style: TextStyle(
                color: cs.onSurface.withOpacity(0.4),
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
