import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../theme/app_colors.dart';
import '../product/product_form_screen.dart';
import 'change_status_modal_widget.dart';

class AdminProductItemWidget extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onDelete;

  const AdminProductItemWidget({
    super.key,
    required this.product,
    this.onDelete,
  });

  String _formatPrice(int price) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(price);
  }

  Widget _buildProductImage(List<String>? imageUrls) {
    final imageUrl = imageUrls?.firstOrNull;

    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: AppColors.lightSecondary,
            child: Icon(
              PhosphorIconsRegular.image,
              color: AppColors.fontSecondary,
              size: 40,
            ),
          );
        },
      );
    }

    return Container(
      color: AppColors.lightSecondary,
      child: Icon(
        PhosphorIconsRegular.image,
        color: AppColors.fontSecondary,
        size: 40,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 100,
                  height: 100,
                  child: _buildProductImage(product.imageUrl),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name ?? 'Produk Tanpa Nama',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.fontPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatPrice(product.price ?? 0),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.primaryBase,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lightSecondary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        product.category ?? '-',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.fontSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          'Stok : ${product.stock ?? 0}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.fontSecondary),
                        ),
                        if (product.isLowStock == true) ...[
                          const SizedBox(width: 8),
                          Icon(
                            PhosphorIconsFill.checkCircle,
                            size: 16,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Menipis',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.warning),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  label: 'Edit',
                  icon: PhosphorIconsRegular.pencil,
                  onTap: () async {
                    final result = await context.push(
                      '${ProductFormScreen.routeName}?id=${product.id}',
                    );
                    if (result == true && context.mounted) {
                      WidgetsBinding.instance.addPostFrameCallback((_) async {
                        if (!context.mounted) return;
                        final productProvider = Provider.of<ProductProvider>(
                          context,
                          listen: false,
                        );
                        await productProvider.getProductsWithFilters(
                          page: 1,
                          limit: 20,
                        );
                      });
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionButton(
                  label: 'Ubah Status',
                  icon: PhosphorIconsRegular.arrowsClockwise,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) =>
                          ChangeStatusModalWidget(product: product),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionButton(
                  label: 'Hapus',
                  icon: PhosphorIconsRegular.trash,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(
                          'Hapus Produk',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        content: Text(
                          'Apakah Anda yakin ingin menghapus produk ini?',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              'Batal',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.fontSecondary),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              onDelete?.call();
                            },
                            child: Text(
                              'Hapus',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: AppColors.lightError,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  isDestructive: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isDestructive;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(
            color: isDestructive
                ? AppColors.lightError
                : AppColors.borderPrimary,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isDestructive
                  ? AppColors.lightError
                  : AppColors.fontPrimary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isDestructive
                    ? AppColors.lightError
                    : AppColors.fontPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
