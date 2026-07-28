import 'package:flutter/material.dart';
import 'package:petcare/screens/data/order_data.dart';
import 'package:petcare/screens/models/order_model.dart';
import 'package:petcare/screens/services/marketplace_service.dart';
import 'package:petcare/utils/app_colors.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  bool isLoading = true;
  String _filterStatus = 'All';

  final List<String> _statusFilters = ['All', 'pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled'];

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  Future<void> loadOrders() async {
    setState(() => isLoading = true);
    final fetched = await MarketplaceService.getAllOrders();
    setState(() {
      orders.clear();
      orders.addAll(fetched);
      isLoading = false;
    });
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':   return Colors.orange;
      case 'processing': return AppColors.primary;
      case 'shipped':   return Colors.purple;
      case 'delivered': return Colors.green;
      case 'cancelled': return Colors.red;
      default:          return Colors.grey;
    }
  }

  IconData _statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':    return Icons.hourglass_top_rounded;
      case 'processing': return Icons.autorenew_rounded;
      case 'shipped':    return Icons.local_shipping_rounded;
      case 'delivered':  return Icons.check_circle_rounded;
      case 'cancelled':  return Icons.cancel_rounded;
      default:           return Icons.circle_outlined;
    }
  }

  List<OrderModel> get _filteredOrders {
    if (_filterStatus == 'All') return orders;
    return orders.where((o) => o.status.toLowerCase() == _filterStatus.toLowerCase()).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            const Icon(Icons.pets, color: AppColors.primary, size: 22),
            const SizedBox(width: 8),
            const Text('PET', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 18)),
            const Text('Care', style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(4)),
              child: const Text('ORDERS', style: TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
            onPressed: loadOrders,
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : Column(
              children: [
                // ── Summary stats bar ──
                _buildSummaryBar(),

                // ── Filter chips ──
                _buildFilterBar(),

                // ── Orders list ──
                Expanded(
                  child: _filteredOrders.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.inbox_rounded, size: 64, color: Colors.grey.shade300),
                              const SizedBox(height: 14),
                              Text(
                                'No $_filterStatus orders found',
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 15),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: loadOrders,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: _filteredOrders.length,
                            itemBuilder: (context, index) =>
                                _OrderCard(
                                  order: _filteredOrders[index],
                                  statusColor: _statusColor,
                                  statusIcon: _statusIcon,
                                  onStatusChanged: (order, value) async {
                                    final success = await MarketplaceService.updateOrderStatus(order.id!, value);
                                    if (success) {
                                      setState(() => order.status = value);
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                          content: Text('Order #${order.id} updated to $value'),
                                          backgroundColor: AppColors.primary,
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ));
                                      }
                                    } else {
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                                          content: Text('Failed to update order'),
                                          backgroundColor: Colors.red,
                                          behavior: SnackBarBehavior.floating,
                                        ));
                                      }
                                    }
                                  },
                                ),
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildSummaryBar() {
    final counts = {
      'Total': orders.length,
      'Pending': orders.where((o) => o.status.toLowerCase() == 'pending').length,
      'Delivered': orders.where((o) => o.status.toLowerCase() == 'delivered').length,
      'Cancelled': orders.where((o) => o.status.toLowerCase() == 'cancelled').length,
    };
    final colors = {
      'Total': AppColors.primary,
      'Pending': Colors.orange,
      'Delivered': Colors.green,
      'Cancelled': Colors.red,
    };

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: counts.entries.map((e) {
          return Expanded(
            child: Column(
              children: [
                Text(
                  e.value.toString(),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colors[e.key],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  e.key,
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      height: 44,
      color: Colors.white,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: _statusFilters.length,
        itemBuilder: (_, i) {
          final s = _statusFilters[i];
          final selected = _filterStatus == s;
          return GestureDetector(
            onTap: () => setState(() => _filterStatus = s),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                s,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Order Card ───────────────────────────────────────────
class _OrderCard extends StatefulWidget {
  final OrderModel order;
  final Color Function(String) statusColor;
  final IconData Function(String) statusIcon;
  final Future<void> Function(OrderModel, String) onStatusChanged;

  const _OrderCard({
    required this.order,
    required this.statusColor,
    required this.statusIcon,
    required this.onStatusChanged,
  });

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final sColor = widget.statusColor(order.status);
    final sIcon  = widget.statusIcon(order.status);

    // Format date
    String formattedDate = '';
    try {
      final d = DateTime.parse(order.orderDate);
      formattedDate = '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      formattedDate = order.orderDate;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header: order ID + status ──
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Order ID badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Order #${order.id}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: sColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(sIcon, size: 13, color: sColor),
                          const SizedBox(width: 4),
                          Text(
                            // order.status[0].toUpperCase() + order.status.substring(1),
                            order.status.isNotEmpty
                            ? order.status[0].toUpperCase() + order.status.substring(1)
                            : 'Pending',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: sColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // ── Product thumbnails row ──
                if (order.items.isNotEmpty)
                  SizedBox(
                    height: 64,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: order.items.length,
                      itemBuilder: (_, i) {
                        final item = order.items[i];
                        final imgUrl = item.product.image.isNotEmpty ? item.product.image : null;
                        return Container(
                          margin: const EdgeInsets.only(right: 10),
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                            color: Colors.grey.shade50,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(11),
                            child: imgUrl != null
                                ? Image.network(
                                    imgUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.inventory_2_outlined,
                                      color: AppColors.textSecondary,
                                      size: 28,
                                    ),
                                  )
                                : const Icon(
                                    Icons.inventory_2_outlined,
                                    color: AppColors.textSecondary,
                                    size: 28,
                                  ),
                          ),
                        );
                      },
                    ),
                  ),

                const SizedBox(height: 14),

                // ── Quick info row ──
                Row(
                  children: [
                    _infoChip(Icons.calendar_today_outlined, formattedDate),
                    const SizedBox(width: 12),
                    _infoChip(Icons.shopping_bag_outlined, '${order.items.length} item${order.items.length != 1 ? 's' : ''}'),
                    const Spacer(),
                    Text(
                      'Rs. ${order.total.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // ── Expand/Collapse toggle ──
                GestureDetector(
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Row(
                    children: [
                      Text(
                        _expanded ? 'Hide Details' : 'View Details',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        _expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Expanded Details ──
          if (_expanded) ...[
            Divider(height: 1, color: Colors.grey.shade100),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Customer info section
                  _sectionTitle(Icons.person_outline_rounded, 'Customer Details'),
                  const SizedBox(height: 10),
                  _detailRow(Icons.phone_outlined, 'Phone', order.phone),
                  _detailRow(Icons.location_on_outlined, 'Address', order.address),
                  _detailRow(Icons.payment_outlined, 'Payment', order.paymentMethod),

                  const SizedBox(height: 16),

                  // Order items section
                  _sectionTitle(Icons.shopping_cart_outlined, 'Order Items'),
                  const SizedBox(height: 10),
                  ...order.items.map((item) => _buildProductRow(item)),

                  const SizedBox(height: 16),

                  // Total
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Order Total',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Rs. ${order.total.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Update status dropdown
                  _sectionTitle(Icons.edit_rounded, 'Update Status'),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white,
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _normalizeStatus(order.status),
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
                        items: ['pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled']
                            .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: widget.statusColor(s),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(s, style: const TextStyle(fontSize: 14)),
                                    ],
                                  ),
                                ))
                            .toList(),
                        onChanged: (value) async {
                          if (value != null) {
                            await widget.onStatusChanged(order, value);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _normalizeStatus(String status) {
    const valid = ['pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled'];
    for (final v in valid) {
      if (v.toLowerCase() == status.toLowerCase()) return v;
    }
    return 'pending';
  }

  Widget _buildProductRow(dynamic item) {
    final product = item.product;
    final imgUrl = product.image.isNotEmpty ? product.image : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          // Product image
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 52,
              height: 52,
              color: Colors.grey.shade200,
              child: imgUrl != null
                  ? Image.network(
                      imgUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.inventory_2_outlined,
                        color: AppColors.textSecondary,
                        size: 24,
                      ),
                    )
                  : const Icon(Icons.inventory_2_outlined, color: AppColors.textSecondary, size: 24),
            ),
          ),
          const SizedBox(width: 12),
          // Name + price
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  'Rs. ${product.price.toStringAsFixed(0)} × ${item.quantity}',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          // Line total
          Text(
            'Rs. ${(product.price * item.quantity).toStringAsFixed(0)}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : '—',
              style: const TextStyle(fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}
