import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/sale.dart';
import '../../widgets/currency_text.dart';

class SaleDetailScreen extends StatefulWidget {
  final int saleId;
  const SaleDetailScreen({super.key, required this.saleId});

  @override
  State<SaleDetailScreen> createState() => _SaleDetailScreenState();
}

class _SaleDetailScreenState extends State<SaleDetailScreen> {
  final _api = ApiService();
  Sale? _sale;
  List<Map<String, dynamic>> _installments = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _api.getSale(widget.saleId),
        _api.getInstallments(widget.saleId),
      ]);
      final saleData = results[0] as Map<String, dynamic>;
      final installmentsData = results[1] as List<dynamic>;
      if (!mounted) return;
      setState(() {
        _sale = Sale.fromJson(saleData);
        _installments = installmentsData.cast<Map<String, dynamic>>();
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
      appBar: AppBar(title: const Text('Detalle de venta')),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: cs.primary))
          : _sale == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.receipt_long_outlined,
                          size: 48, color: cs.onSurface.withOpacity(0.15)),
                      const SizedBox(height: 12),
                      Text('Venta no encontrada',
                          style: TextStyle(
                              color: cs.onSurface.withOpacity(0.5),
                              fontSize: 15)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadAll,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildHeader(),
                      if (_sale!.isCredit) ...[
                        const SizedBox(height: 12),
                        _buildCreditProgress(),
                      ],
                      const SizedBox(height: 12),
                      _buildItems(),
                      if (_sale!.isCredit && _installments.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildInstallmentsTimeline(),
                      ],
                      const SizedBox(height: 12),
                      _buildPayments(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeader() {
    final sale = _sale!;
    final cs = Theme.of(context).colorScheme;
    final isPaid = sale.pendingBalance <= 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: sale.isCredit ? cs.tertiaryContainer : cs.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cs.surface.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  sale.isCredit
                      ? Icons.credit_score_rounded
                      : Icons.payments_rounded,
                  color: sale.isCredit
                      ? const Color(0xFFD97706)
                      : const Color(0xFF059669),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Venta #${sale.id}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sale.typeLabel,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: sale.isCredit
                            ? const Color(0xFFD97706)
                            : const Color(0xFF059669),
                      ),
                    ),
                  ],
                ),
              ),
              if (isPaid)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF059669),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_rounded,
                          size: 14, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'Pagada',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Colors.black12),
          const SizedBox(height: 12),
          _infoRow('Cliente', sale.clientName, bold: true),
          _infoRow(
            'Total',
            '\$${sale.total.toStringAsFixed(0)}',
            bold: true,
          ),
          if (sale.isCredit) ...[
            _infoRow(
                'Pago inicial', '\$${sale.initialPayment.toStringAsFixed(0)}'),
            _infoRow('Cuotas',
                '${sale.installments} x \$${sale.installmentAmount.toStringAsFixed(0)}'),
            _infoRow('Frecuencia', sale.frequencyLabel),
            _infoRow(
              'Pendiente',
              '\$${sale.pendingBalance.toStringAsFixed(0)}',
              valueColor:
                  isPaid ? const Color(0xFF059669) : const Color(0xFFDC2626),
              bold: true,
            ),
          ],
          _infoRow(
            'Fecha',
            sale.createdAt.toLocal().toString().split('.')[0],
          ),
        ],
      ),
    );
  }

  Widget _buildCreditProgress() {
    final sale = _sale!;
    final cs = Theme.of(context).colorScheme;
    final total = sale.total;
    final paid = total - sale.pendingBalance;
    final progress = total > 0 ? (paid / total).clamp(0.0, 1.0) : 0.0;
    final isPaid = sale.pendingBalance <= 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.trending_up_rounded, size: 18, color: cs.primary),
              const SizedBox(width: 8),
              Text(
                'Progreso de pago',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: cs.onSurface,
                ),
              ),
              const Spacer(),
              Text(
                '${(progress * 100).toInt()}%',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: isPaid ? const Color(0xFF059669) : cs.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: cs.outline.withOpacity(0.15),
              valueColor: AlwaysStoppedAnimation<Color>(
                isPaid ? const Color(0xFF059669) : cs.primary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pagado: \$${paid.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 12,
                  color: cs.onSurface.withOpacity(0.5),
                ),
              ),
              Text(
                'Total: \$${total.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItems() {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shopping_bag_outlined,
                  size: 18, color: cs.onSurface.withOpacity(0.5)),
              const SizedBox(width: 8),
              Text(
                'Productos',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._sale!.items.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            final isLast = i == _sale!.items.length - 1;
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: !isLast
                  ? BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: cs.outline.withOpacity(0.08),
                        ),
                      ),
                    )
                  : null,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: cs.primary.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'x${item['quantity']}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: cs.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item['product_name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  CurrencyText(
                    amount: double.parse(item['subtotal'].toString()),
                    showSign: false,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildInstallmentsTimeline() {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.timeline_rounded,
                  size: 18, color: cs.onSurface.withOpacity(0.5)),
              const SizedBox(width: 8),
              Text(
                'Cronograma de cuotas',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._installments.asMap().entries.map((entry) {
            final i = entry.key;
            final inst = entry.value;
            final status = inst['status'] as String;
            final isOverdue = inst['is_overdue'] as bool;
            final number = inst['number'];
            final amount = double.parse(inst['amount'].toString());
            final dueDate = inst['due_date'];
            final paidAt = inst['paid_at'];
            final isLast = i == _installments.length - 1;

            Color statusColor;
            String statusLabel;
            IconData statusIcon;

            if (status == 'paid') {
              statusColor = const Color(0xFF059669);
              statusLabel = 'Pagada';
              statusIcon = Icons.check_circle_rounded;
            } else if (isOverdue) {
              statusColor = const Color(0xFFDC2626);
              statusLabel = 'Vencida';
              statusIcon = Icons.warning_amber_rounded;
            } else {
              statusColor = const Color(0xFFD97706);
              statusLabel = 'Pendiente';
              statusIcon = Icons.schedule_rounded;
            }

            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Timeline column
                  SizedBox(
                    width: 24,
                    child: Column(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: status == 'paid'
                                ? statusColor
                                : statusColor.withOpacity(0.3),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: statusColor,
                              width: status == 'paid' ? 0 : 2,
                            ),
                          ),
                        ),
                        if (!isLast)
                          Expanded(
                            child: Container(
                              width: 2,
                              color: cs.outline.withOpacity(0.15),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Content
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.only(
                        bottom: isLast ? 0 : 12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Cuota #$number',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Icon(statusIcon,
                                        size: 14, color: statusColor),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Vence: $dueDate',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: cs.onSurface.withOpacity(0.45),
                                  ),
                                ),
                                if (paidAt != null)
                                  Text(
                                    'Pagada: ${paidAt.toString().split('T')[0]}',
                                    style: TextStyle(
                                        fontSize: 12, color: statusColor),
                                  ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              CurrencyText(
                                amount: amount,
                                showSign: false,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: statusColor,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                statusLabel,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: statusColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPayments() {
    if (!_sale!.isCredit) return const SizedBox.shrink();

    final cs = Theme.of(context).colorScheme;
    final isPaid = _sale!.pendingBalance <= 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long_outlined,
                  size: 18, color: cs.onSurface.withOpacity(0.5)),
              const SizedBox(width: 8),
              Text(
                'Abonos',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const Spacer(),
              if (!isPaid)
                TextButton.icon(
                  onPressed: () async {
                    await Navigator.pushNamed(
                      context,
                      '/sales/payment',
                      arguments: {
                        'sale_id': _sale!.id,
                        'pending_balance': _sale!.pendingBalance,
                      },
                    );
                    _loadAll();
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Abonar'),
                )
              else
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF059669),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_rounded,
                          size: 14, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'Pagada',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (_sale!.payments.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  children: [
                    Icon(Icons.savings_outlined,
                        size: 32, color: cs.onSurface.withOpacity(0.15)),
                    const SizedBox(height: 8),
                    Text(
                      'Sin abonos registrados',
                      style: TextStyle(
                          color: cs.onSurface.withOpacity(0.4), fontSize: 13),
                    ),
                  ],
                ),
              ),
            )
          else
            ..._sale!.payments.asMap().entries.map((entry) {
              final i = entry.key;
              final payment = entry.value;
              final isLast = i == _sale!.payments.length - 1;

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: !isLast
                    ? BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: cs.outline.withOpacity(0.08),
                          ),
                        ),
                      )
                    : null,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF059669).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.payments_rounded,
                          size: 16, color: Color(0xFF059669)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CurrencyText(
                            amount: double.parse(payment['amount'].toString()),
                            showSign: false,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          if (payment['note'] != '')
                            Text(
                              payment['note'],
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurface.withOpacity(0.4),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      DateTime.parse(payment['created_at'])
                          .toLocal()
                          .toString()
                          .split('.')[0],
                      style: TextStyle(
                        fontSize: 11,
                        color: cs.onSurface.withOpacity(0.35),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value,
      {Color? valueColor, bool bold = false}) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: cs.onSurface.withOpacity(0.5),
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: valueColor ?? cs.onSurface,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
