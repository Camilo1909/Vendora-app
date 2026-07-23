import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/product.dart';
import '../../widgets/currency_text.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _api = ApiService();
  final _searchController = TextEditingController();
  List<Product> _products = [];
  List<Product> _filtered = [];
  bool _loading = true;
  bool _isGrid = true;
  String _filterType = 'all';

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => _loading = true);
    try {
      final data = await _api.getProducts();
      if (!mounted) return;
      setState(() {
        _products = data.map((j) => Product.fromJson(j)).toList();
        _applyFilters();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  void _applyFilters() {
    var list = List<Product>.from(_products);
    if (_filterType == 'inventory') {
      list = list.where((p) => p.isInventory).toList();
    } else if (_filterType == 'commission') {
      list = list.where((p) => !p.isInventory).toList();
    }
    final query = _searchController.text.toLowerCase();
    if (query.isNotEmpty) {
      list = list
          .where((p) =>
              p.name.toLowerCase().contains(query) ||
              p.sku.toLowerCase().contains(query))
          .toList();
    }
    _filtered = list;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos'),
        actions: [
          IconButton(
            icon: Icon(
                _isGrid ? Icons.view_list_rounded : Icons.grid_view_rounded),
            onPressed: () => setState(() => _isGrid = !_isGrid),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_products',
        onPressed: () async {
          await Navigator.pushNamed(context, '/products/new');
          _loadProducts();
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nuevo'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() => _applyFilters()),
              decoration: InputDecoration(
                hintText: 'Buscar productos...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _applyFilters());
                        },
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _FilterChip(
                  label: 'Todos',
                  selected: _filterType == 'all',
                  onTap: () {
                    setState(() {
                      _filterType = 'all';
                      _applyFilters();
                    });
                  },
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Inventario',
                  selected: _filterType == 'inventory',
                  onTap: () {
                    setState(() {
                      _filterType = 'inventory';
                      _applyFilters();
                    });
                  },
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Encargo',
                  selected: _filterType == 'commission',
                  onTap: () {
                    setState(() {
                      _filterType = 'commission';
                      _applyFilters();
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: _loading
                ? Center(
                    child: CircularProgressIndicator(
                        color: cs.primary, strokeWidth: 2.5))
                : _filtered.isEmpty
                    ? _buildEmptyState(cs)
                    : _isGrid
                        ? _buildGrid(cs)
                        : _buildList(cs),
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
                Icons.inventory_2_outlined,
                size: 48,
                color: cs.primary.withOpacity(0.4),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _searchController.text.isNotEmpty
                  ? 'Sin resultados'
                  : 'No hay productos',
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
                  : 'Toca "Nuevo" para agregar tu primer producto',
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

  Widget _buildGrid(ColorScheme cs) {
    return RefreshIndicator(
      onRefresh: _loadProducts,
      color: cs.primary,
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.82,
        ),
        itemCount: _filtered.length,
        itemBuilder: (context, index) {
          final product = _filtered[index];
          return _ProductGridCard(
            product: product,
            onTap: () async {
              await Navigator.pushNamed(context, '/products/edit',
                  arguments: {'product': product});
              _loadProducts();
            },
          );
        },
      ),
    );
  }

  Widget _buildList(ColorScheme cs) {
    return RefreshIndicator(
      onRefresh: _loadProducts,
      color: cs.primary,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _filtered.length,
        itemBuilder: (context, index) {
          final product = _filtered[index];
          return Card(
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: product.isInventory
                      ? const Color(0xFFDBEAFE)
                      : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  product.isInventory
                      ? Icons.inventory_2_rounded
                      : Icons.sell_rounded,
                  color: product.isInventory
                      ? const Color(0xFF2563EB)
                      : const Color(0xFFD97706),
                  size: 22,
                ),
              ),
              title: Text(product.name,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${product.sku} · ${product.typeLabel}',
                  style: const TextStyle(fontSize: 12)),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  CurrencyText(
                    amount: product.salePrice,
                    showSign: false,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  if (product.isInventory)
                    Text(
                      'Stock: ${product.stock}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: product.isLowStock
                            ? const Color(0xFFDC2626)
                            : cs.onSurface.withOpacity(0.4),
                      ),
                    ),
                ],
              ),
              onTap: () async {
                await Navigator.pushNamed(context, '/products/edit',
                    arguments: {'product': product});
                _loadProducts();
              },
            ),
          );
        },
      ),
    );
  }
}

class _ProductGridCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const _ProductGridCard({required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: product.isInventory
                          ? const Color(0xFFDBEAFE)
                          : const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      product.isInventory
                          ? Icons.inventory_2_rounded
                          : Icons.sell_rounded,
                      color: product.isInventory
                          ? const Color(0xFF2563EB)
                          : const Color(0xFFD97706),
                      size: 18,
                    ),
                  ),
                  const Spacer(),
                  if (product.isLowStock)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Stock bajo',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFDC2626),
                        ),
                      ),
                    ),
                ],
              ),
              const Spacer(),
              Text(
                product.name,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                product.typeLabel,
                style: TextStyle(
                    fontSize: 11, color: cs.onSurface.withOpacity(0.5)),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CurrencyText(
                    amount: product.salePrice,
                    showSign: false,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  if (product.isInventory)
                    Text(
                      'Stock: ${product.stock}',
                      style: TextStyle(
                        fontSize: 11,
                        color: product.isLowStock
                            ? const Color(0xFFDC2626)
                            : cs.onSurface.withOpacity(0.4),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? cs.primary : cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: selected ? cs.onPrimary : cs.onSurface.withOpacity(0.6),
          ),
        ),
      ),
    );
  }
}
