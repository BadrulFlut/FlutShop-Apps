import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../../providers/auth_provider.dart';
import '../../../providers/product_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/function.dart';
import '../../product/daftar_product_screen.dart';
import '../../product/detail_product_screen.dart';
import '../../settings/settings_screen.dart';
import '../../widgets/auto_slider_widget.dart';
import '../../widgets/avatar_alias_widget.dart';
import '../../widgets/product_widget.dart';
import '../../widgets/search_widget.dart';

class UserWidget extends StatefulWidget {
  const UserWidget({super.key});

  @override
  State<UserWidget> createState() => _UserWidgetState();
}

class _UserWidgetState extends State<UserWidget> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Debouncer _searchDebouncer = Debouncer(milliseconds: 500);

  final List<AutoSliderItem> items = [
    const AutoSliderItem(
      imageUrl:
          'https://images.unsplash.com/photo-1519125323398-675f0ddb6308?auto=format&fit=crop&w=900&q=80',
      title: 'Solusi Digital Terbaik',
      description:
          'Kami hadir untuk mempercepat pertumbuhan bisnis Anda dengan teknologi inovatif.',
    ),
    const AutoSliderItem(
      imageUrl:
          'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=900&q=80',
      title: 'Keamanan Data Terjamin',
      description:
          'Percayakan data penting Anda pada platform kami yang aman dan terpercaya.',
    ),
    const AutoSliderItem(
      imageUrl:
          'https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e?auto=format&fit=crop&w=900&q=80',
      title: 'Antarmuka Mudah Dipakai',
      description:
          'Nikmati kemudahan penggunaan dengan desain yang intuitif dan modern.',
    ),
    const AutoSliderItem(
      imageUrl:
          'https://images.unsplash.com/photo-1465101162946-4377e57745c3?auto=format&fit=crop&w=900&q=80',
      title: 'Layanan 24/7',
      description:
          'Tim support kami siap membantu Anda kapan pun selama 24 jam setiap hari.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final productProvider = Provider.of<ProductProvider>(
        context,
        listen: false,
      );
      productProvider.initializeProducts();
    });

    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;

      final productProvider = Provider.of<ProductProvider>(
        context,
        listen: false,
      );

      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.position.pixels;

      if (productProvider.shouldLoadMore(currentScroll, maxScroll)) {
        productProvider.loadMoreProducts();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _searchDebouncer.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebouncer.call(() {
      final productProvider = Provider.of<ProductProvider>(
        context,
        listen: false,
      );
      productProvider.searchProducts(value);
    });
  }

  double _calculateExpandedHeight(BuildContext context) {
    final safeAreaTop = MediaQuery.of(context).padding.top;
    final screenHeight = MediaQuery.of(context).size.height;

    final contentHeight = safeAreaTop + 50 + 56 + 20 + 150 + 10;

    final maxHeight = screenHeight * 0.4;

    return contentHeight.clamp(200.0, maxHeight);
  }

  @override
  Widget build(BuildContext context) {
    final expandedHeight = _calculateExpandedHeight(context);

    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        return RefreshIndicator(
          onRefresh: () => productProvider.refreshProducts(),
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverAppBar(
                pinned: false,
                expandedHeight: expandedHeight,
                foregroundColor: AppColors.backgroundPrimary,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                flexibleSpace: FlexibleSpaceBar(
                  background: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SafeArea(
                      child: Column(
                        children: [
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Consumer<AuthProvider>(
                                builder: (context, authProvider, child) {
                                  final userName =
                                      authProvider.currentUser?.name ?? 'User';
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Halo $userName',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: AppColors.fontPrimary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                      Text(
                                        'Jelajah produk terkait dari kami',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: AppColors.fontSecondary,
                                            ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                              const Spacer(),
                              Consumer<AuthProvider>(
                                builder: (context, authProvider, child) {
                                  final userName =
                                      authProvider.currentUser?.name ?? 'User';
                                  final userInitials = userName.isNotEmpty
                                      ? userName.substring(0, 1).toUpperCase()
                                      : 'U';
                                  return InkWell(
                                    onTap: () {
                                      context.push(SettingsScreen.routeName);
                                    },
                                    child: AvatarAliasWidget(
                                      text: userInitials,
                                      width: 40,
                                      height: 40,
                                      radius: 100,
                                      onTap: () {
                                        context.push('/settings');
                                      },
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          SearchWidget(
                            controller: _searchController,
                            hintText: 'Cari produk',
                            onChanged: _onSearchChanged,
                          ),
                          const SizedBox(height: 20),
                          AutoSlider(
                            items: items,
                            height: 150,
                            interval: const Duration(seconds: 4),
                            borderRadius: BorderRadius.circular(16),
                            autoPlay: true,
                            imageFit: BoxFit.cover,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      color: AppColors.lightSecondary,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rekomendasi',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: AppColors.fontPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                          Text(
                            'Produk - produk pilihan terbaik dari kami',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.fontSecondary),
                          ),
                          const SizedBox(height: 16),
                          productProvider.isLoading &&
                                  productProvider.products.isEmpty
                              ? const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(32.0),
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              : productProvider.products.isEmpty
                              ? Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(32.0),
                                    child: Column(
                                      children: [
                                        Icon(
                                          PhosphorIconsRegular.package,
                                          size: 64,
                                          color: AppColors.fontSecondary,
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          'Tidak ada produk',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                color: AppColors.fontSecondary,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  primary: false,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        mainAxisSpacing: 20,
                                        crossAxisSpacing: 16,
                                        childAspectRatio: 0.8,
                                      ),
                                  itemBuilder: (context, index) {
                                    final product =
                                        productProvider.products[index];
                                    return InkWell(
                                      onTap: () {
                                        context.push(
                                          '${DetailProdukScreen.routeName}?id=${product.id}',
                                        );
                                      },
                                      child: ProductWidget(product: product),
                                    );
                                  },
                                  itemCount: min(
                                    productProvider.products.length,
                                    6,
                                  ),
                                ),
                          const SizedBox(height: 16),
                          // if (productProvider.products.length > 6)
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    context.push(DaftarProdukScreen.routeName);
                                  },
                                  child: Text(
                                    'Lihat Semua',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: AppColors.primaryBase,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
