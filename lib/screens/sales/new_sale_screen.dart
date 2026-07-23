import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../models/product.dart';
import '../../models/client.dart';
import '../../widgets/currency_text.dart';

class NewSaleScreen extends StatefulWidget {
  const NewSaleScreen({super.key});

  @override
  State<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends State<NewSaleScreen> {
  final _api = ApiService();
  final _searchClientController = TextEditingController();
  final _searchProductController = TextEditingController();
  final _initialPaymentController = TextEditingController();
  final _scrollController = ScrollController();

  Client? _selectedClient;
  List<Client> _clients = [];
  List<Product> _products = [];
  List<Map<String, dynamic>> _items = [];
  String _saleType = 'cash';
  int _installments = 3;
  String _paymentFrequency = 'monthly';
  DateTime _firstInstallmentDate = DateTime.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadClients();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchClientController.dispose();
    _searchProductController.dispose();
    _initialPaymentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadClients() async {
    try {
      final data = await _api.getClients();
      if (!mounted) return;
      setState(() => _clients = data.map((j) => Client.fromJson(j)).toList());
    } catch (_) {}
  }

  Future<void> _loadProducts() async {
    try {
      final data = await _api.getProducts();
      if (!mounted) return;
      setState(() => _products = data.map((j) => Product.fromJson(j)).toList());
    } catch (_) {}
  }

  double get _total =>
      _items.fold(0, (sum, item) => sum + (item['subtotal'] as double));
  double get _initialPayment {
    final text = _initialPaymentController.text;
    return text.isEmpty ? 0 : double.tryParse(text) ?? 0;
  }

  double get _remaining => _total - _initialPayment;
  double get _installmentAmount =>
      _installments > 0 ? _remaining / _installments : 0;

  void _addItem(Product product) {
    setState(() {
      _items.add({
        'product_id': product.id,
        'product_name': product.name,
        'quantity': 1,
        'unit_price': product.salePrice,
        'subtotal': product.salePrice,
      });
    });
  }

  Future<void> _save() async {
    if (_selectedClient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un cliente')),
      );
      return;
    }
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agrega al menos un producto')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final data = {
        'client_id': _selectedClient!.id,
        'type': _saleType,
        'initial_payment': _initialPayment,
        'items': _items
            .map((item) => {
                  'product_id': item['product_id'],
                  'quantity': item['quantity'],
                  'unit_price': item['unit_price'],
                })
            .toList(),
      };

      if (_saleType == 'credit') {
        data['installments'] = _installments;
        data['payment_frequency'] = _paymentFrequency;
        data['first_installment_date'] =
            _firstInstallmentDate.toIso8601String().split('T')[0];
      }

      await _api.createSale(data);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Venta registrada')),
      );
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

  Future<void> _showCreateClientDialog() async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    bool saving = false;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Nuevo cliente'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nombre *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration:
                      const InputDecoration(labelText: 'Teléfono (WhatsApp) *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration:
                      const InputDecoration(labelText: 'Email (opcional)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (nameController.text.trim().isEmpty ||
                          phoneController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                              content:
                                  Text('Nombre y teléfono son requeridos')),
                        );
                        return;
                      }
                      setDialogState(() => saving = true);
                      try {
                        final data = await _api.createClient({
                          'name': nameController.text.trim(),
                          'phone': phoneController.text.trim(),
                          'email': emailController.text.trim(),
                        });
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop(data);
                        }
                      } catch (e) {
                        setDialogState(() => saving = false);
                        if (dialogContext.mounted) {
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            SnackBar(content: Text('Error: $e')),
                          );
                        }
                      }
                    },
              child: saving
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Crear'),
            ),
          ],
        ),
      ),
    );

    if (result != null && mounted) {
      final newClient = Client.fromJson(result);
      await _loadClients();
      setState(() => _selectedClient = newClient);
    }
  }

  Future<void> _showCreateProductDialog() async {
    final nameController = TextEditingController();
    final costPriceController = TextEditingController();
    final salePriceController = TextEditingController();
    final stockController = TextEditingController(text: '0');
    String productType = 'inventory';
    bool saving = false;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Nuevo producto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nombre *'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: productType,
                  decoration: const InputDecoration(labelText: 'Tipo'),
                  items: const [
                    DropdownMenuItem(
                        value: 'inventory', child: Text('Inventario')),
                    DropdownMenuItem(
                        value: 'commission', child: Text('Encargo/Comisión')),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => productType = v ?? 'inventory'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: costPriceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration:
                      const InputDecoration(labelText: 'Precio de compra *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: salePriceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration:
                      const InputDecoration(labelText: 'Precio de venta *'),
                ),
                const SizedBox(height: 12),
                if (productType == 'inventory')
                  TextField(
                    controller: stockController,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Stock inicial'),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (nameController.text.trim().isEmpty ||
                          costPriceController.text.trim().isEmpty ||
                          salePriceController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'Nombre, precio compra y precio venta son requeridos')),
                        );
                        return;
                      }
                      setDialogState(() => saving = true);
                      try {
                        final data = await _api.createProduct({
                          'name': nameController.text.trim(),
                          'type': productType,
                          'cost_price':
                              double.tryParse(costPriceController.text) ?? 0,
                          'sale_price':
                              double.tryParse(salePriceController.text) ?? 0,
                          'stock': int.tryParse(stockController.text) ?? 0,
                        });
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop(data);
                        }
                      } catch (e) {
                        setDialogState(() => saving = false);
                        if (dialogContext.mounted) {
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            SnackBar(content: Text('Error: $e')),
                          );
                        }
                      }
                    },
              child: saving
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Crear'),
            ),
          ],
        ),
      ),
    );

    if (result != null && mounted) {
      final newProduct = Product.fromJson(result);
      await _loadProducts();
      _addItem(newProduct);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva venta'),
        actions: [
          if (_items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_items.length} ${_items.length == 1 ? 'item' : 'items'}',
                    style: TextStyle(
                      color: cs.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              children: [
                _buildSectionHeader(
                  'Cliente',
                  Icons.person_outline_rounded,
                  cs.primary,
                ),
                const SizedBox(height: 8),
                _buildClientSelector(),
                const SizedBox(height: 24),
                _buildSectionHeader(
                  'Productos',
                  Icons.inventory_2_outlined,
                  const Color(0xFF7C3AED),
                ),
                const SizedBox(height: 8),
                _buildProductSelector(),
                const SizedBox(height: 8),
                if (_items.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  _buildItemsList(),
                ],
                const SizedBox(height: 24),
                _buildSectionHeader(
                  'Tipo de pago',
                  Icons.payment_outlined,
                  const Color(0xFFD97706),
                ),
                const SizedBox(height: 8),
                _buildPaymentOptions(),
                if (_items.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _buildSummary(),
                ],
              ],
            ),
          ),
          if (_items.isNotEmpty) _buildFloatingBar(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String label, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }

  Widget _buildClientSelector() {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Autocomplete<Client>(
          optionsBuilder: (textEditingValue) {
            if (textEditingValue.text.isEmpty) return _clients;
            return _clients.where((c) =>
                c.name
                    .toLowerCase()
                    .contains(textEditingValue.text.toLowerCase()) ||
                c.phone.contains(textEditingValue.text));
          },
          displayStringForOption: (c) => '${c.name} - ${c.phone}',
          onSelected: (c) => setState(() => _selectedClient = c),
          fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              decoration: InputDecoration(
                hintText: 'Buscar por nombre o teléfono...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _selectedClient != null
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          controller.clear();
                          setState(() => _selectedClient = null);
                        },
                      )
                    : null,
              ),
              onSubmitted: (_) => onSubmitted(),
            );
          },
        ),
        if (_selectedClient != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cs.primary.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.person, color: cs.onPrimary, size: 16),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedClient!.name,
                        style: TextStyle(
                          color: cs.onSurface,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        _selectedClient!.phone,
                        style: TextStyle(
                          color: cs.onSurface.withOpacity(0.5),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.check_circle_rounded, color: cs.primary, size: 20),
              ],
            ),
          ),
        ],
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _showCreateClientDialog,
            icon: const Icon(Icons.add_circle_outline, size: 18),
            label: const Text('Crear cliente'),
          ),
        ),
      ],
    );
  }

  Widget _buildProductSelector() {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 120,
          child: _products.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.inventory_2_outlined,
                          size: 32, color: cs.onSurface.withOpacity(0.2)),
                      const SizedBox(height: 8),
                      Text(
                        'No hay productos',
                        style: TextStyle(
                          color: cs.onSurface.withOpacity(0.4),
                          fontSize: 13,
                        ),
                      ),
                      TextButton(
                        onPressed: _showCreateProductDialog,
                        child: const Text('Crear producto'),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _products.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final product = _products[index];
                    final isInInventory = product.type == 'inventory';
                    final accentColor = isInInventory
                        ? const Color(0xFF0D9488)
                        : const Color(0xFF7C3AED);

                    return GestureDetector(
                      onTap: () => _addItem(product),
                      child: Container(
                        width: 130,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: accentColor.withOpacity(0.15),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: accentColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                isInInventory
                                    ? Icons.inventory_2_rounded
                                    : Icons.sell_rounded,
                                size: 22,
                                color: accentColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                            const Spacer(),
                            CurrencyText(
                              amount: product.salePrice,
                              showSign: false,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                                color: accentColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _showCreateProductDialog,
            icon: const Icon(Icons.add_circle_outline, size: 18),
            label: const Text('Crear producto'),
          ),
        ),
      ],
    );
  }

  Widget _buildItemsList() {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Agregados',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface.withOpacity(0.6),
                  ),
            ),
            const Spacer(),
            CurrencyText(
              amount: _total,
              showSign: false,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: cs.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ..._items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return Dismissible(
            key: ValueKey('item_$i'),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => setState(() => _items.removeAt(i)),
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: cs.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.delete_outline_rounded,
                  color: cs.onErrorContainer, size: 22),
            ),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: cs.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'x${item['quantity']}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: cs.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item['product_name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  CurrencyText(
                    amount: item['subtotal'] as double,
                    showSign: false,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPaymentOptions() {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildSaleTypeCard(
              'Contado',
              Icons.payments_outlined,
              const Color(0xFF059669),
              _saleType == 'cash',
              () => setState(() => _saleType = 'cash'),
            ),
            const SizedBox(width: 10),
            _buildSaleTypeCard(
              'Crédito',
              Icons.credit_score_outlined,
              const Color(0xFFD97706),
              _saleType == 'credit',
              () => setState(() => _saleType = 'credit'),
            ),
          ],
        ),
        if (_saleType == 'credit') ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFD97706).withOpacity(0.2),
              ),
            ),
            child: Column(
              children: [
                CurrencyField(
                  controller: _initialPaymentController,
                  labelText: 'Pago inicial (opcional)',
                  prefixIcon: Icons.monetization_on_outlined,
                  onChanged: () => setState(() {}),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<int>(
                  value: _installments,
                  decoration: const InputDecoration(
                    labelText: 'Número de cuotas',
                    prefixIcon: Icon(Icons.calendar_month_outlined),
                  ),
                  items: List.generate(24, (i) => i + 1)
                      .map((n) =>
                          DropdownMenuItem(value: n, child: Text('$n cuotas')))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _installments = v);
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _paymentFrequency,
                  decoration: const InputDecoration(
                    labelText: 'Frecuencia de pago',
                    prefixIcon: Icon(Icons.repeat_rounded),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'weekly', child: Text('Semanal')),
                    DropdownMenuItem(
                        value: 'biweekly', child: Text('Quincenal')),
                    DropdownMenuItem(value: 'monthly', child: Text('Mensual')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _paymentFrequency = v);
                  },
                ),
                const SizedBox(height: 14),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.event_outlined,
                        color: const Color(0xFFD97706), size: 22),
                  ),
                  title: const Text('Fecha primera cuota'),
                  subtitle: Text(
                    DateFormat('dd/MM/yyyy').format(_firstInstallmentDate),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded,
                      color: cs.onSurface.withOpacity(0.3)),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _firstInstallmentDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setState(() => _firstInstallmentDate = picked);
                    }
                  },
                ),
                if (_remaining > 0) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Cuota: ${_paymentFrequency == 'weekly' ? 'Semanal' : _paymentFrequency == 'biweekly' ? 'Quincenal' : 'Mensual'}',
                          style: TextStyle(
                            fontSize: 13,
                            color: cs.onSurface.withOpacity(0.6),
                          ),
                        ),
                        CurrencyText(
                          amount: _installmentAmount,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: cs.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSaleTypeCard(
    String label,
    IconData icon,
    Color color,
    bool selected,
    VoidCallback onTap,
  ) {
    final cs = Theme.of(context).colorScheme;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.08) : cs.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? color : cs.outline.withOpacity(0.15),
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon,
                  color: selected ? color : cs.onSurface.withOpacity(0.4),
                  size: 28),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 14,
                  color: selected ? color : cs.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummary() {
    if (_items.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline.withOpacity(0.1)),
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
                'Resumen',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _summaryRow('Total', _total,
              fontWeight: FontWeight.w800, fontSize: 16),
          if (_saleType == 'credit') ...[
            const SizedBox(height: 4),
            _summaryRow('Inicial', _initialPayment),
            _summaryRow('Saldo', _remaining,
                color: const Color(0xFFDC2626), fontWeight: FontWeight.w700),
            const SizedBox(height: 8),
            const Divider(height: 1),
            const SizedBox(height: 8),
            _summaryRow('Cuotas', 0,
                customValue:
                    '$_installments cuotas de \$${_installmentAmount.toStringAsFixed(0)}'),
            _summaryRow('Frecuencia', 0,
                customValue: _paymentFrequency == 'weekly'
                    ? 'Semanal'
                    : _paymentFrequency == 'biweekly'
                        ? 'Quincenal'
                        : 'Mensual'),
            _summaryRow('Primera cuota', 0,
                customValue:
                    DateFormat('dd/MM/yyyy').format(_firstInstallmentDate)),
          ],
        ],
      ),
    );
  }

  Widget _summaryRow(String label, double value,
      {Color? color,
      String? customValue,
      FontWeight fontWeight = FontWeight.w600,
      double fontSize = 14}) {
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
              fontSize: fontSize - 1,
            ),
          ),
          if (customValue != null)
            Text(
              customValue,
              style: TextStyle(
                fontWeight: fontWeight,
                color: color,
                fontSize: fontSize,
              ),
            )
          else
            CurrencyText(
              amount: value,
              style: TextStyle(
                fontWeight: fontWeight,
                color: color,
                fontSize: fontSize,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFloatingBar() {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: cs.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Total',
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurface.withOpacity(0.5),
                  ),
                ),
                CurrencyText(
                  amount: _total,
                  showSign: false,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: cs.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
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
                              'Registrar venta',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
