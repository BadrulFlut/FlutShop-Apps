import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:intl/intl.dart';

import '../../models/product_model.dart';
import '../../theme/app_colors.dart';

class ProductWidget extends StatelessWidget {
  final ProductModel product;
  final double rating;
  final int soldCount;
  final int? discount;

  const ProductWidget({
    super.key,
    required this.product,
    this.rating = 4.9,
    this.soldCount = 0,
    this.discount,
  });

  String _formatPrice(int price) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp. ',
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
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: AspectRatio(
            aspectRatio: 1.3,
            child: _buildProductImage(product.imageUrl),
          ),
        ),
        Spacer(),
        Text(
          product.name ?? 'Produk Tanpa Nama',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.fontPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              _formatPrice(product.price ?? 0),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.primaryBase,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (discount != null && discount! > 0) ...[
              const SizedBox(width: 8),
              Stack(
                children: [
                  SvgPicture.string(
                    '<svg xmlns="http://www.w3.org/2000/svg" width="49" height="21" viewBox="0 0 49 21" fill="none"><path d="M0 2C0 0.89543 0.89543 0 2 0H41V21H2C0.895431 21 0 20.1046 0 19V2Z" fill="#FFF2E6"/><path d="M41 0H49L41 10.2667L49 21H41V10.2667V0Z" fill="#FFF2E6"/></svg>',
                  ),
                  Positioned.fill(
                    child: Center(
                      child: Text(
                        '-$discount%',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.primaryBase,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Icon(PhosphorIconsFill.star, color: AppColors.warning, size: 16),
            const SizedBox(width: 4),
            Text(
              rating.toStringAsFixed(1),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(width: 4),
            Text("•", style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(width: 4),
            Text(
              '$soldCount Terjual',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }
}
