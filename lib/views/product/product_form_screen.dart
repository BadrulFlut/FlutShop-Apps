import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../config/env_config.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../services/image_service.dart';
import '../../theme/app_colors.dart';
import '../widgets/custom_appbar_widget.dart';
import '../widgets/custom_text_field_widget.dart';

class ProductFormScreen extends StatefulWidget {
  final ProductModel? product;
  final String? productId;

  const ProductFormScreen({super.key, this.product, this.productId});

  static const String routeName = '/product-form';

  bool get isEditMode => product != null || productId != null;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _lowStockThresholdController = TextEditingController();

  String? _selectedCategory;
  String? _selectedStockUnit;
  bool _isActive = true;
  List<String> _imageUrls = [];
  List<File> _selectedImages = [];
  bool _isUploadingImage = false;

  final List<String> _categories = [
    'meja',
    'kursi',
    'baju',
    'sepatu',
    'makanan',
    'kaos',
    'celana',
  ];

  final List<String> _stockUnits = ['pcs', 'kg', 'liter', 'pack'];

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode) {
      if (widget.product != null) {
        _loadProductData(widget.product!);
      } else if (widget.productId != null && widget.productId!.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _fetchProduct();
        });
      }
    }
  }

  Future<void> _fetchProduct() async {
    final productProvider = Provider.of<ProductProvider>(
      context,
      listen: false,
    );
    await productProvider.getProductById(widget.productId!);
    if (productProvider.productDetail != null && mounted) {
      setState(() {
        _loadProductData(productProvider.productDetail!);
      });
    }
  }

  void _loadProductData(ProductModel product) {
    _nameController.text = product.name ?? '';
    _descriptionController.text = product.description ?? '';
    _priceController.text = product.price?.toString() ?? '0';
    _stockController.text = product.stock?.toString() ?? '0';
    _lowStockThresholdController.text =
        product.lowStockThreshold?.toString() ?? '0';
    _selectedCategory = product.category;
    _selectedStockUnit = product.stockUnit ?? 'pcs';
    _isActive = product.isActive ?? true;
    _imageUrls = product.imageUrl ?? [];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _lowStockThresholdController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      final ImagePicker picker = ImagePicker();
      final List<XFile> images = await picker.pickMultiImage();

      if (images.isNotEmpty && mounted) {
        setState(() {
          _selectedImages = images.map((xfile) => File(xfile.path)).toList();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih gambar: ${e.toString()}'),
            backgroundColor: AppColors.lightError,
          ),
        );
      }
    }
  }

  Future<List<String>?> _uploadImages() async {
    if (_selectedImages.isEmpty) return _imageUrls;

    final List<String> uploadedUrls = List<String>.from(_imageUrls);
    final ImageService imageService = ImageService();

    for (final imageFile in _selectedImages) {
      setState(() {
        _isUploadingImage = true;
      });

      final response = await imageService.uploadImage(imageFile);

      if (response.success && response.data != null) {
        final imageUrl = response.data!;

        final fullUrl = '${EnvConfig.baseUrl}$imageUrl';
        uploadedUrls.add(fullUrl);
      } else {
        setState(() {
          _isUploadingImage = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal mengupload gambar: ${response.message}'),
              backgroundColor: AppColors.lightError,
            ),
          );
        }
        return null;
      }
    }

    setState(() {
      _isUploadingImage = false;
    });

    return uploadedUrls;
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategory == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Pilih kategori produk')));
      return;
    }

    if (_selectedStockUnit == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Pilih unit stok')));
      return;
    }

    final productProvider = Provider.of<ProductProvider>(
      context,
      listen: false,
    );

    setState(() {
      _isUploadingImage = true;
    });

    final uploadedImageUrls = await _uploadImages();

    if (uploadedImageUrls == null) {
      return;
    }

    setState(() {
      _isUploadingImage = false;
    });

    final price = int.tryParse(_priceController.text.replaceAll('.', '')) ?? 0;
    final stock = int.tryParse(_stockController.text) ?? 0;
    final lowStockThreshold =
        int.tryParse(_lowStockThresholdController.text) ?? 0;

    final imageUrls = uploadedImageUrls;

    if (widget.isEditMode) {
      final productId = widget.product?.id ?? widget.productId;
      if (productId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('ID produk tidak ditemukan')),
          );
        }
        return;
      }

      await productProvider.updateProduct(
        id: productId,
        name: _nameController.text.trim(),
        category: _selectedCategory!,
        description: _descriptionController.text.trim(),
        price: price,
        stock: stock,
        stockUnit: _selectedStockUnit!,
        isActive: _isActive,
        lowStockThreshold: lowStockThreshold,
        lowStockUnit: _selectedStockUnit!,
        imageUrl: imageUrls.isNotEmpty ? imageUrls : null,
      );

      if (productProvider.errorMessage == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Produk berhasil diperbarui')),
        );
        context.pop(true);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              productProvider.errorMessage ?? 'Gagal memperbarui produk',
            ),
          ),
        );
      }
    } else {
      await productProvider.createProduct(
        name: _nameController.text.trim(),
        category: _selectedCategory!,
        description: _descriptionController.text.trim(),
        price: price,
        stock: stock,
        stockUnit: _selectedStockUnit!,
        isActive: _isActive,
        lowStockThreshold: lowStockThreshold,
        lowStockUnit: _selectedStockUnit!,
        imageUrl: imageUrls.isNotEmpty ? imageUrls : null,
      );

      if (productProvider.errorMessage == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Produk berhasil ditambahkan')),
        );
        context.pop(true);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              productProvider.errorMessage ?? 'Gagal menambahkan produk',
            ),
          ),
        );
      }
    }
  }

  void _removeImage(int index) {
    setState(() {
      if (index < _imageUrls.length) {
        _imageUrls.removeAt(index);
      } else {
        final selectedIndex = index - _imageUrls.length;
        _selectedImages.removeAt(selectedIndex);
      }
    });
  }

  List<String> get _allImageUrls {
    final List<String> urls = List.from(_imageUrls);
    urls.addAll(_selectedImages.map((file) => file.path));
    return urls;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: CustomAppBarWidget(
        title: Text(
          widget.isEditMode ? 'Edit Produk' : 'Tambah Produk',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.fontPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        foregroundColor: AppColors.fontPrimary,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 4),
            color: AppColors.lightSecondary,
          ),
        ),
      ),
      body: Consumer<ProductProvider>(
        builder: (context, productProvider, child) {
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.isEditMode ? 'Edit Produk' : 'Tambah Produk',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: AppColors.fontPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.isEditMode
                              ? 'Perbarui detail produk untuk memperbarui inventaris.'
                              : 'Masukkan detail produk untuk menambahkannya ke inventaris.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.fontSecondary),
                        ),
                        const SizedBox(height: 24),

                        _buildImageUploadSection(),
                        const SizedBox(height: 24),

                        CustomTextInputWidget(
                          titleText: 'Nama Produk',
                          isRequired: true,
                          controller: _nameController,
                          hintText: 'Masukan nama produk',
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Nama produk wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        _buildCategoryDropdown(),
                        const SizedBox(height: 16),

                        CustomTextInputWidget(
                          titleText: 'Deskripsi Produk',
                          controller: _descriptionController,
                          hintText: 'Masukan deskripsi produk',
                          maxLines: 4,
                          minLines: 3,
                        ),
                        const SizedBox(height: 16),
                        Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Harga Satuan",
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                Text(
                                  '*',
                                  style:
                                      (Theme.of(
                                        context,
                                      ).textTheme.bodyMedium)?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.error,
                                      ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.lightSecondary,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Rp',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: AppColors.fontPrimary,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: CustomTextInputWidget(
                                    controller: _priceController,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    hintText: '0',
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      TextInputFormatter.withFunction((
                                        oldValue,
                                        newValue,
                                      ) {
                                        String digits = newValue.text
                                            .replaceAll('.', '');
                                        if (digits.isEmpty) {
                                          return newValue.copyWith(text: '');
                                        }
                                        final formatted = digits
                                            .replaceAllMapped(
                                              RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
                                              (Match m) => '${m[1]}.',
                                            );
                                        return TextEditingValue(
                                          text: formatted,
                                          selection: TextSelection.collapsed(
                                            offset: formatted.length,
                                          ),
                                        );
                                      }),
                                    ],
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Harga satuan wajib diisi';
                                      }
                                      final priceString = value.replaceAll(
                                        '.',
                                        '',
                                      );
                                      final price = int.tryParse(priceString);
                                      if (price == null || price <= 0) {
                                        return 'Harga harus lebih dari 0';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: CustomTextInputWidget(
                                titleText: 'Stok Awal',
                                isRequired: true,
                                controller: _stockController,
                                hintText: '0',
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Stok wajib diisi';
                                  }
                                  final stock = int.tryParse(value);
                                  if (stock == null || stock < 0) {
                                    return 'Stok tidak valid';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(child: _buildStockUnitDropdown()),
                          ],
                        ),
                        const SizedBox(height: 16),

                        _buildStatusSection(),
                        const SizedBox(height: 16),

                        if (widget.isEditMode) _buildLowStockThreshold(),
                      ],
                    ),
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  border: Border(
                    top: BorderSide(color: AppColors.borderPrimary, width: 1),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: _ButtonConfirmation(
                          onTap: () => context.pop(),
                          color: AppColors.backgroundPrimary,
                          border: Border.all(color: AppColors.borderPrimary),
                          child: Text(
                            'Batal',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.fontPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ButtonConfirmation(
                          onTap:
                              (_isUploadingImage || productProvider.isLoading)
                              ? null
                              : _handleSubmit,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (_isUploadingImage ||
                                  productProvider.isLoading)
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              else ...[
                                Text(
                                  widget.isEditMode ? 'Simpan' : 'Tambah',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  PhosphorIconsBold.check,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildImageUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gambar Produk',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _pickImages,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            height: 150,
            decoration: BoxDecoration(
              color: AppColors.lightSecondary,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderPrimary),
            ),
            child: _allImageUrls.isEmpty
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        PhosphorIconsRegular.image,
                        size: 48,
                        color: AppColors.fontSecondary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Unggah Gambar',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.fontSecondary,
                        ),
                      ),
                    ],
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        ..._allImageUrls.asMap().entries.map((entry) {
                          final index = entry.key;
                          final url = entry.value;
                          final isFile = index >= _imageUrls.length;

                          return Container(
                            margin: const EdgeInsets.only(right: 8),
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.borderPrimary,
                              ),
                            ),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: isFile
                                      ? Image.file(
                                          File(url),
                                          width: 120,
                                          height: 120,
                                          fit: BoxFit.cover,
                                        )
                                      : Image.network(
                                          url,
                                          width: 120,
                                          height: 120,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                                return Container(
                                                  color:
                                                      AppColors.lightSecondary,
                                                  child: Icon(
                                                    PhosphorIconsRegular.image,
                                                    color:
                                                        AppColors.fontSecondary,
                                                  ),
                                                );
                                              },
                                        ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: InkWell(
                                    onTap: () => _removeImage(index),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.6,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        PhosphorIconsRegular.x,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        InkWell(
                          onTap: _pickImages,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: AppColors.lightSecondary,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.borderPrimary,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  PhosphorIconsRegular.plus,
                                  size: 32,
                                  color: AppColors.fontSecondary,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Tambah',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: AppColors.fontSecondary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Kategori Produk',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              '*',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () {
            showModalBottomSheet(
              context: context,
              builder: (context) {
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: _categories.length,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedCategory = category;
                        });
                        Navigator.pop(context);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              category,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: _selectedCategory == category
                                        ? AppColors.primaryBase
                                        : AppColors.fontPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                            Radio(
                              visualDensity: VisualDensity.compact,
                              value: category,
                              groupValue: _selectedCategory,
                              onChanged: (value) {
                                setState(() {
                                  _selectedCategory = value as String;
                                });
                                Navigator.pop(context);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.borderPrimary),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedCategory ?? 'Pilih kategori',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: _selectedCategory != null
                        ? AppColors.fontPrimary
                        : AppColors.fontSecondary,
                  ),
                ),
                Icon(
                  PhosphorIconsRegular.caretDown,
                  size: 20,
                  color: AppColors.fontSecondary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStockUnitDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Unit', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        InkWell(
          onTap: () {
            showModalBottomSheet(
              context: context,
              builder: (context) {
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: _stockUnits.length,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemBuilder: (context, index) {
                    final unit = _stockUnits[index];
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedStockUnit = unit;
                        });
                        Navigator.pop(context);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              unit,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: _selectedStockUnit == unit
                                        ? AppColors.primaryBase
                                        : AppColors.fontPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                            Radio(
                              visualDensity: VisualDensity.compact,
                              value: unit,
                              groupValue: _selectedStockUnit,
                              onChanged: (value) {
                                setState(() {
                                  _selectedStockUnit = value as String;
                                });
                                Navigator.pop(context);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.borderPrimary),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedStockUnit ?? 'Unit',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: _selectedStockUnit != null
                        ? AppColors.fontPrimary
                        : AppColors.fontSecondary,
                  ),
                ),
                Icon(
                  PhosphorIconsRegular.caretDown,
                  size: 20,
                  color: AppColors.fontSecondary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.backgroundPrimary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderPrimary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Status Produk',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            'Sistem akan menandai produk sebagai "Menipis" secara otomatis jika stoknya mendekati habis.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.fontSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                _isActive ? 'Aktif' : 'Nonaktif',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.fontPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 12),
              Switch(
                value: _isActive,
                activeColor: AppColors.primaryBase,
                inactiveThumbColor: AppColors.fontSecondary,
                inactiveTrackColor: AppColors.borderPrimary,
                trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
                onChanged: (value) {
                  setState(() {
                    _isActive = value;
                  });
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLowStockThreshold() {
    return CustomTextInputWidget(
      titleText: 'Produk Menipis',
      controller: _lowStockThresholdController,
      hintText: '0',
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      helperText: 'Jumlah stok minimum sebelum dianggap menipis',
    );
  }
}

class _ButtonConfirmation extends StatelessWidget {
  final VoidCallback? onTap;
  final Widget child;
  final Color? color;
  final Border? border;
  final double? borderRadius;
  const _ButtonConfirmation({
    required this.onTap,
    required this.child,
    this.color = AppColors.primaryBase,
    this.border,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(borderRadius ?? 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius ?? 12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius ?? 12),
            border: border,
          ),
          child: child,
        ),
      ),
    );
  }
}
