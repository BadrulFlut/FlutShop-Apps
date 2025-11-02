import 'package:base_project/views/widgets/custom_appbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/function.dart';
import '../widgets/active_filter_widget.dart';
import '../widgets/admin_product_item_widget.dart';
import '../widgets/filter_dropdown_category_widget.dart';
import '../widgets/product_widget.dart';
import '../widgets/search_widget.dart';
import '../widgets/switch_asc_desc_widget.dart';
import 'detail_product_screen.dart';
import 'product_form_screen.dart';

class DaftarProdukScreen extends StatefulWidget {
  const DaftarProdukScreen({super.key});

  static const String routeName = '/daftar-produk';

  @override
  State<DaftarProdukScreen> createState() => _DaftarProdukScreenState();
}

class _DaftarProdukScreenState extends State<DaftarProdukScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _searchDebouncer = Debouncer(milliseconds: 500);
  final ScrollController _scrollController = ScrollController();

  final List<String> _sortFields = [
    'name',
    'category',
    'created_at',
    'price',
    'stock',
  ];

  final Map<String, String> _sortFieldLabels = {
    'name': 'Nama Produk',
    'category': 'Kategori',
    'created_at': 'Tanggal',
    'price': 'Harga',
    'stock': 'Stok',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final productProvider = Provider.of<ProductProvider>(
        context,
        listen: false,
      );
      productProvider.getProductsWithFilters(page: 1, limit: 20);
    });

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebouncer.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final productProvider = Provider.of<ProductProvider>(
      context,
      listen: false,
    );

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (productProvider.shouldLoadMore(currentScroll, maxScroll)) {
      productProvider.loadMoreProductsWithFilters();
    }
  }

  void _onSearchChanged(String value) {
    _searchDebouncer.call(() {
      final productProvider = Provider.of<ProductProvider>(
        context,
        listen: false,
      );
      productProvider.setSearch(value);
      productProvider.getProductsWithFilters(
        page: 1,
        limit: 20,
        search: value,
        sortField: productProvider.sortField,
        sortOrder: productProvider.sortOrder,
      );
    });
  }

  void _onSortFieldChanged(String? value) {
    final productProvider = Provider.of<ProductProvider>(
      context,
      listen: false,
    );
    final currentOrder = productProvider.sortOrder ?? 'asc';
    productProvider.setSort(value, value != null ? currentOrder : null);
    productProvider.getProductsWithFilters(
      page: 1,
      limit: 20,
      search: _searchController.text,
      sortField: value,
      sortOrder: value != null ? currentOrder : null,
    );
  }

  void _onSortOrderChanged(SortOrder order) {
    final productProvider = Provider.of<ProductProvider>(
      context,
      listen: false,
    );
    final sortOrder = order == SortOrder.ascending ? 'asc' : 'desc';
    productProvider.setSortOrder(sortOrder);
    productProvider.getProductsWithFilters(
      page: 1,
      limit: 20,
      search: _searchController.text,
      sortField: productProvider.sortField,
      sortOrder: sortOrder,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ProductProvider, AuthProvider>(
      builder: (context, productProvider, authProvider, child) {
        final isAdminOrSuperAdmin = authProvider.isAdminOrSuperAdmin;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: CustomAppBarWidget(
            title: SearchWidget(
              controller: _searchController,
              hintText: 'Cari produk',
              onChanged: _onSearchChanged,
            ),
            actions: [
              IconButton(
                icon: Icon(
                  PhosphorIconsRegular.dotsThreeVertical,
                  color: AppColors.fontPrimary,
                ),
                onPressed: () {
                  // Handle menu
                },
              ),
            ],
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            elevation: 0,
            centerTitle: true,
            titleSpacing: 0,
          ),
          body: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    FilterDropdownCategoryWidget(
                      label: 'Urutkan',
                      items: _sortFields
                          .map((field) => _sortFieldLabels[field] ?? field)
                          .toList(),
                      selectedValue: productProvider.sortField != null
                          ? _sortFieldLabels[productProvider.sortField]
                          : null,
                      onChanged: (value) {
                        if (value != null) {
                          final fieldKey = _sortFieldLabels.entries
                              .firstWhere((e) => e.value == value)
                              .key;
                          _onSortFieldChanged(fieldKey);
                        } else {
                          _onSortFieldChanged(null);
                        }
                      },
                    ),
                    const SizedBox(width: 8),
                    ActiveFilterWidget(
                      activeFilterCount: productProvider.activeFilterCount,
                      onTap: () {
                        _searchController.clear();
                        productProvider.clearFilters();
                        productProvider.getProductsWithFilters(
                          page: 1,
                          limit: 20,
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    if (productProvider.sortField != null)
                      SwitchAscDescWidget(
                        initialOrder: productProvider.sortOrder == 'desc'
                            ? SortOrder.descending
                            : SortOrder.ascending,
                        onChanged: _onSortOrderChanged,
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 4),
                color: AppColors.lightSecondary,
              ),
              Expanded(
                child:
                    productProvider.isLoading &&
                        productProvider.products.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : productProvider.products.isEmpty
                    ? RefreshIndicator(
                        onRefresh: () async {
                          final productProvider = Provider.of<ProductProvider>(
                            context,
                            listen: false,
                          );
                          await productProvider.refreshProductsWithFilters();
                        },
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: SizedBox(
                            height: MediaQuery.of(context).size.height * 0.7,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    PhosphorIconsRegular.package,
                                    size: 64,
                                    color: AppColors.fontSecondary,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Tidak ada produk',
                                    style: Theme.of(context).textTheme.bodyLarge
                                        ?.copyWith(
                                          color: AppColors.fontSecondary,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          final productProvider = Provider.of<ProductProvider>(
                            context,
                            listen: false,
                          );
                          await productProvider.refreshProductsWithFilters();
                        },
                        child: isAdminOrSuperAdmin
                            ? ListView.separated(
                                controller: _scrollController,
                                separatorBuilder: (context, index) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  color: AppColors.lightSecondary,
                                ),
                                itemBuilder: (context, index) {
                                  if (index ==
                                      productProvider.products.length) {
                                    // Load more indicator
                                    return productProvider.isLoadingMore
                                        ? const Padding(
                                            padding: EdgeInsets.all(16.0),
                                            child: Center(
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                          )
                                        : const SizedBox.shrink();
                                  }
                                  final product =
                                      productProvider.products[index];
                                  return AdminProductItemWidget(
                                    product: product,
                                    onDelete: () {
                                      productProvider.deleteProduct(product.id);
                                    },
                                  );
                                },
                                itemCount:
                                    productProvider.products.length +
                                    (productProvider.isLoadingMore ? 1 : 0),
                                physics: const AlwaysScrollableScrollPhysics(),
                              )
                            : GridView.builder(
                                controller: _scrollController,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      mainAxisSpacing: 20,
                                      crossAxisSpacing: 16,
                                      childAspectRatio: 0.8,
                                    ),
                                itemBuilder: (context, index) {
                                  if (index ==
                                      productProvider.products.length) {
                                    return productProvider.isLoadingMore
                                        ? const Center(
                                            child: CircularProgressIndicator(),
                                          )
                                        : const SizedBox.shrink();
                                  }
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
                                itemCount:
                                    productProvider.products.length +
                                    (productProvider.isLoadingMore ? 1 : 0),
                                physics: const AlwaysScrollableScrollPhysics(),
                              ),
                      ),
              ),
            ],
          ),
          floatingActionButton: isAdminOrSuperAdmin
              ? FloatingActionButton(
                  onPressed: () async {
                    final result = await context.push(
                      ProductFormScreen.routeName,
                    );
                    if (result == true && context.mounted) {
                      final productProvider = Provider.of<ProductProvider>(
                        context,
                        listen: false,
                      );
                      await productProvider.getProductsWithFilters(
                        page: 1,
                        limit: 20,
                      );
                    }
                  },
                  backgroundColor: AppColors.primaryBase,
                  child: Icon(PhosphorIconsBold.plus, color: Colors.white),
                )
              : null,
        );
      },
    );
  }
}
