import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/currency_text.dart';

class PaymentScreen extends StatefulWidget {
  final int saleId;
  final double pendingBalance;
  const PaymentScreen({
    super.key,
    required this.saleId,
    required this.pendingBalance,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _api = ApiService();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  bool _saving = false;
  double? _nextInstallmentAmount;

  @override
  void initState() {
    super.initState();
    _loadNextInstallment();
  }

  Future<void> _loadNextInstallment() async {
    try {
      final installments = await _api.getInstallments(widget.saleId);
      final pending = installments
          .where((i) => i['status'] == 'pending')
          .toList()
        ..sort((a, b) => (a['number'] as int).compareTo(b['number'] as int));
      if (pending.isNotEmpty && mounted) {
        final amount = double.parse(pending.first['amount'].toString());
        setState(() {
          _nextInstallmentAmount = amount;
          _amountController.text = amount.toStringAsFixed(0);
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  double get _currentAmount => double.tryParse(_amountController.text) ?? 0;

  Future<void> _save() async {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa un monto válido')),
      );
      return;
    }

    if (amount > widget.pendingBalance) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'El monto excede el saldo pendiente de \$${widget.pendingBalance.toStringAsFixed(0)}'),
        ),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      await _api.createPayment(widget.saleId, {
        'amount': amount,
        'note': _noteController.text.trim(),
      });

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar abono')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBalanceCard(),
            if (_nextInstallmentAmount != null) ...[
              const SizedBox(height: 12),
              _buildNextInstallmentHint(),
            ],
            const SizedBox(height: 28),
            _buildSectionHeader(
                'Monto del abono', Icons.monetization_on_outlined, cs.primary),
            const SizedBox(height: 12),
            CurrencyField(
              controller: _amountController,
              labelText: 'Monto',
              prefixIcon: Icons.monetization_on_outlined,
              autofocus: true,
            ),
            const SizedBox(height: 12),
            _buildQuickAmountButtons(),
            const SizedBox(height: 20),
            _buildSectionHeader(
                'Nota', Icons.note_outlined, cs.onSurface.withOpacity(0.4)),
            const SizedBox(height: 10),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Nota (opcional)',
                hintText: 'Ej: Pago cuota 2',
                prefixIcon: Icon(Icons.note_outlined),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: (_saving || _currentAmount <= 0) ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  disabledBackgroundColor: cs.primary.withOpacity(0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_rounded, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Registrar abono',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    final total = widget.pendingBalance;
    final amount = _currentAmount;
    final progress = total > 0 ? (amount / total).clamp(0.0, 1.0) : 0.0;
    final remainingAfter = total - amount;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFDC2626), Color(0xFFEF4444)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFDC2626).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Circular progress
              SizedBox(
                width: 100,
                height: 100,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 100,
                      height: 100,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 8,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${(progress * 100).toInt()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Text(
                          'abono',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Saldo pendiente',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                  CurrencyText(
                    amount: total,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              if (amount > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Saldo después',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                        ),
                      ),
                      CurrencyText(
                        amount: remainingAfter > 0 ? remainingAfter : 0,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNextInstallmentHint() {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded,
              color: cs.onPrimaryContainer, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Cuota próxima: \$${_nextInstallmentAmount!.toStringAsFixed(0)}',
              style: TextStyle(
                color: cs.onPrimaryContainer,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _amountController.text =
                    _nextInstallmentAmount!.toStringAsFixed(0);
              });
            },
            child: const Text('Aplicar'),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAmountButtons() {
    final cs = Theme.of(context).colorScheme;
    final total = widget.pendingBalance;

    final presets = [
      {'label': '25%', 'value': total * 0.25},
      {'label': '50%', 'value': total * 0.50},
      {'label': '75%', 'value': total * 0.75},
      {'label': 'Todo', 'value': total},
    ];

    return Row(
      children: presets.map((preset) {
        final isSelected = _currentAmount == preset['value'];
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _amountController.text =
                      (preset['value'] as double).toStringAsFixed(0);
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? cs.primary.withOpacity(0.1)
                      : cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        isSelected ? cs.primary : cs.outline.withOpacity(0.15),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      preset['label'] as String,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: isSelected
                            ? cs.primary
                            : cs.onSurface.withOpacity(0.6),
                      ),
                    ),
                    const SizedBox(height: 2),
                    CurrencyText(
                      amount: preset['value'] as double,
                      showSign: false,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? cs.primary
                            : cs.onSurface.withOpacity(0.4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSectionHeader(String label, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}
