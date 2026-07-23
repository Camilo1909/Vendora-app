import 'package:flutter/material.dart';
import '../../models/sale.dart';
import '../../services/api_service.dart';
import '../../widgets/currency_text.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final _api = ApiService();
  List<Sale> _sales = [];
  bool _loading = true;
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _loadSales();
  }

  Future<void> _loadSales() async {
    setState(() => _loading = true);
    try {
      final typeFilter = _filter == 'all' ? null : _filter;
      final data = await _api.getSales(type: typeFilter);
      if (!mounted) return;
      setState(() {
        _sales = data.map((j) => Sale.fromJson(j)).toList();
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
        title: const Text('Ventas'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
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
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                _FilterPill(
                  label: 'Todas',
                  icon: Icons.receipt_long_rounded,
                  selected: _filter == 'all',
                  onTap: () {
                    setState(() => _filter = 'all');
                    _loadSales();
                  },
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: 'Contado',
                  icon: Icons.payments_rounded,
                  selected: _filter == 'cash',
                  onTap: () {
                    setState(() => _filter = 'cash');
                    _loadSales();
                  },
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: 'Crédito',
                  icon: Icons.credit_card_rounded,
                  selected: _filter == 'credit',
                  onTap: () {
                    setState(() => _filter = 'credit');
                    _loadSales();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? Center(
                    child: CircularProgressIndicator(
                        color: cs.primary, strokeWidth: 2.5))
                : _sales.isEmpty
                    ? _buildEmptyState(cs)
                    : RefreshIndicator(
                        onRefresh: _loadSales,
                        color: cs.primary,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: _sales.length,
                          itemBuilder: (context, index) {
                            final sale = _sales[index];
                            final pending = sale.pendingBalance;
                            final total = sale.total;
                            final paidPercent = total > 0
                                ? ((total - pending) / total).clamp(0.0, 1.0)
                                : 1.0;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: sale.isCredit
                                                ? const Color(0xFFFEF3C7)
                                                : const Color(0xFFD1FAE5),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Icon(
                                            sale.isCredit
                                                ? Icons.credit_card_rounded
                                                : Icons.payments_rounded,
                                            color: sale.isCredit
                                                ? const Color(0xFFD97706)
                                                : const Color(0xFF059669),
                                            size: 22,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                sale.clientName,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.w600),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${sale.typeLabel} · ${sale.createdAt.toLocal().toString().split(' ')[0]}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: cs.onSurface
                                                      .withOpacity(0.5),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            CurrencyText(
                                              amount: sale.total,
                                              showSign: false,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 16,
                                              ),
                                            ),
                                            if (sale.isCredit && pending > 0)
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
                                      ],
                                    ),
                                    if (sale.isCredit) ...[
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                              child: LinearProgressIndicator(
                                                value: paidPercent,
                                                backgroundColor:
                                                    cs.surfaceContainerLow,
                                                color: paidPercent >= 1.0
                                                    ? const Color(0xFF059669)
                                                    : cs.primary,
                                                minHeight: 6,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            '${(paidPercent * 100).toStringAsFixed(0)}%',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: paidPercent >= 1.0
                                                  ? const Color(0xFF059669)
                                                  : cs.onSurface
                                                      .withOpacity(0.5),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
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
                Icons.receipt_long_outlined,
                size: 48,
                color: cs.primary.withOpacity(0.4),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No hay ventas',
              style: TextStyle(
                color: cs.onSurface.withOpacity(0.6),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Registra tu primera venta desde el botón +',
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

class _FilterPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? cs.primary : cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? cs.onPrimary : cs.onSurface.withOpacity(0.5),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: selected ? cs.onPrimary : cs.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
