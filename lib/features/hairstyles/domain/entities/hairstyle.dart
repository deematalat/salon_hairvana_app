class Hairstyle {
  final String id;
  final String name;
  final String gender;
  final String length;
  final String color;
  final List<String> tags;
  final String description;
  final String imageUrl;
  final String? arModelUrl;
  final String? segmentedImageUrl;
  final String salonId;
  final String updatedAt;
  final String createdAt;

  const Hairstyle({
    required this.id,
    required this.name,
    required this.gender,
    required this.length,
    required this.color,
    required this.tags,
    required this.description,
    required this.imageUrl,
    this.arModelUrl,
    this.segmentedImageUrl,
    required this.salonId,
    required this.updatedAt,
    required this.createdAt,
  });

  factory Hairstyle.fromJson(Map<String, dynamic> json) {
    return Hairstyle(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      gender: json['gender'] ?? '',
      length: json['length'] ?? '',
      color: json['color'] ?? '',
      tags: json['tags'] != null 
          ? List<String>.from(json['tags'])
          : [],
      description: json['description'] ?? '',
      imageUrl: json['image_url'] ?? '',
      arModelUrl: json['ar_model_url'],
      segmentedImageUrl: json['segmented_image_url'],
      salonId: json['salon_id'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      createdAt: json['createdAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'gender': gender,
      'length': length,
      'color': color,
      'tags': tags,
      'description': description,
      'image_url': imageUrl,
      'ar_model_url': arModelUrl,
      'segmented_image_url': segmentedImageUrl,
      'salon_id': salonId,
      'updatedAt': updatedAt,
      'createdAt': createdAt,
    };
  }

  Hairstyle copyWith({
    String? id,
    String? name,
    String? gender,
    String? length,
    String? color,
    List<String>? tags,
    String? description,
    String? imageUrl,
    String? arModelUrl,
    String? segmentedImageUrl,
    String? salonId,
    String? updatedAt,
    String? createdAt,
  }) {
    return Hairstyle(
      id: id ?? this.id,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      length: length ?? this.length,
      color: color ?? this.color,
      tags: tags ?? this.tags,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      arModelUrl: arModelUrl ?? this.arModelUrl,
      segmentedImageUrl: segmentedImageUrl ?? this.segmentedImageUrl,
      salonId: salonId ?? this.salonId,
      updatedAt: updatedAt ?? this.updatedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
} 