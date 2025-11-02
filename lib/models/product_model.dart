class ProductModel {
  final String id;
  final String? name;
  final String? category;
  final String? description;
  final int? price;
  final int? stock;
  final String? stockUnit;
  final bool? isActive;
  final int? lowStockThreshold;
  final String? lowStockUnit;
  final List<String>? imageUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool? isLowStock;

  ProductModel({
    required this.id,
    this.name,
    this.category,
    this.description,
    this.price,
    this.stock,
    this.stockUnit,
    this.isActive,
    this.lowStockThreshold,
    this.lowStockUnit,
    this.imageUrl,
    this.createdAt,
    this.updatedAt,
    this.isLowStock,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? '',
      name: json['name'],
      category: json['category'],
      description: json['description'],
      price: json['price'],
      stock: json['stock'],
      stockUnit: json['stock_unit'],
      isActive: json['is_active'],
      lowStockThreshold: json['low_stock_threshold'],
      lowStockUnit: json['low_stock_unit'],
      imageUrl: json['image_url'] != null
          ? (json['image_url'] is List
                ? List<String>.from(json['image_url'])
                : json['image_url'] is String
                ? [json['image_url'] as String]
                : null)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      isLowStock: json['is_low_stock'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'price': price,
      'stock': stock,
      'stock_unit': stockUnit,
      'is_active': isActive,
      'low_stock_threshold': lowStockThreshold,
      'low_stock_unit': lowStockUnit,
      'image_url': imageUrl,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_low_stock': isLowStock,
    };
  }

  ProductModel copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    int? price,
    int? stock,
    String? stockUnit,
    bool? isActive,
    int? lowStockThreshold,
    String? lowStockUnit,
    List<String>? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isLowStock,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      stockUnit: stockUnit ?? this.stockUnit,
      isActive: isActive ?? this.isActive,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      lowStockUnit: lowStockUnit ?? this.lowStockUnit,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isLowStock: isLowStock ?? this.isLowStock,
    );
  }
}

class ProductListResponse {
  final List<ProductModel> data;
  final ProductMetadata metadata;

  ProductListResponse({required this.data, required this.metadata});

  factory ProductListResponse.fromJson(Map<String, dynamic> json) {
    return ProductListResponse(
      data:
          (json['data'] as List<dynamic>?)
              ?.map((item) => ProductModel.fromJson(item))
              .toList() ??
          [],
      metadata: ProductMetadata.fromJson(json['metadata'] ?? {}),
    );
  }
}

class ProductMetadata {
  final int page;
  final int limit;
  final int total;
  final String? sort;

  ProductMetadata({
    required this.page,
    required this.limit,
    required this.total,
    this.sort,
  });

  factory ProductMetadata.fromJson(Map<String, dynamic> json) {
    return ProductMetadata(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
      sort: json['sort'],
    );
  }
}
