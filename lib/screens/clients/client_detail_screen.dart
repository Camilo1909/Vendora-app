import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/currency_text.dart';

class ClientDetailScreen extends StatefulWidget {
  final int clientId;
  const ClientDetailScreen({super.key, required this.clientId});

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  final _api = ApiService();
  Map<String, dynamic>? _client;
  List<dynamic> _sales = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _api.getClient(widget.clientId),
        _api.getClientSales(widget.clientId),
      ]);
      if (!mounted) return;
      setState(() {
        _client = results[0] as Map<String, dynamic>;
        _sales = results[1] as List<dynamic>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_client?['name'] ?? 'Cliente'),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: cs.primary))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: cs.primaryContainer,
                          child: Text(
                            (_client?['name'] ?? '?')
                                .toString()[0]
                                .toUpperCase(),
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: cs.onPrimaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _client?['name'] ?? '',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _client?['phone'] ?? '',
                          style: TextStyle(
                            color: cs.onSurface.withOpacity(0.5),
                          ),
                        ),
                        if (_client?['email'] != null &&
                            _client?['email'] != '')
                          Text(
                            _client?['email'] ?? '',
                            style: TextStyle(
                              color: cs.onSurface.withOpacity(0.5),
                              fontSize: 13,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Text(
                      'Historial de ventas',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    if (_sales.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_sales.length}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: cs.onPrimaryContainer,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                ..._sales.map((sale) => _buildSaleCard(sale)),
                if (_sales.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        children: [
                          Icon(Icons.receipt_long_outlined,
                              size: 40, color: cs.onSurface.withOpacity(0.2)),
                          const SizedBox(height: 8),
                          Text(
                            'Sin ventas registradas',
                            style:
                                TextStyle(color: cs.onSurface.withOpacity(0.4)),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildSaleCard(Map<String, dynamic> sale) {
    final isCredit = sale['type'] == 'credit';
    final pending = double.parse(sale['pending_balance'].toString());

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isCredit ? const Color(0xFFFEF3C7) : const Color(0xFFD1FAE5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            isCredit ? Icons.credit_card_rounded : Icons.payments_rounded,
            color: isCredit ? const Color(0xFFD97706) : const Color(0xFF059669),
            size: 20,
          ),
        ),
        title: Text(
          'Venta #${sale['id']}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          isCredit ? 'Crédito' : 'Contado',
          style: TextStyle(
            color: isCredit ? const Color(0xFFD97706) : const Color(0xFF059669),
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            CurrencyText(
              amount: double.parse(sale['total'].toString()),
              showSign: false,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            if (isCredit && pending > 0)
              Text(
                'Debe: \$${pending.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFFDC2626),
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        onTap: () => Navigator.pushNamed(
          context,
          '/sales/detail',
          arguments: {'sale_id': sale['id']},
        ),
      ),
    );
  }
}
