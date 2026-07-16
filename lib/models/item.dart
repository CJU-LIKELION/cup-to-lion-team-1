class Item {
  final String id;
  final String title;
  final String description;
  final String category; // '공구', '캠핑', '생활가전', '육아'
  final int pricePerDay;
  final int deposit;
  final List<String> imageUrls;
  final String ownerName;
  final double ownerMannerTemp;
  final String ownerAddress;
  final bool isAvailable;
  bool isRented;
  DateTime? rentStartDate;
  DateTime? rentEndDate;
  // Offset on the mock map (values between 0.0 and 1.0 for relative coordinate plotting)
  final double mapX;
  final double mapY;
  final String? beforeRentImage;
  final String? afterRentImage;
  final bool isRentConfirmed;

  Item({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.pricePerDay,
    required this.deposit,
    required this.imageUrls,
    required this.ownerName,
    required this.ownerMannerTemp,
    required this.ownerAddress,
    this.isAvailable = true,
    this.isRented = false,
    this.rentStartDate,
    this.rentEndDate,
    required this.mapX,
    required this.mapY,
    this.beforeRentImage,
    this.afterRentImage,
    this.isRentConfirmed = false,
  });

  // 백엔드 ItemResponse -> 프론트 Item 매핑. 지도(mapX/mapY)와 동네(ownerAddress)는
  // 서버에 아직 없는 필드라 id 기반으로 임시 값을 만들어 데모에서 흩뿌려 보이게 한다.
  factory Item.fromJson(Map<String, dynamic> json) {
    final numId = json['id'] is int ? json['id'] as int : int.tryParse(json['id'].toString()) ?? 0;
    final images = (json['imageUrls'] as List?)?.map((e) => e.toString()).toList() ?? [];

    return Item(
      id: json['id'].toString(),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '기타',
      pricePerDay: (json['pricePerDay'] as num?)?.toInt() ?? 0,
      deposit: (json['deposit'] as num?)?.toInt() ?? 0,
      imageUrls: images.isEmpty ? [''] : images,
      ownerName: json['ownerName'] as String? ?? '',
      ownerMannerTemp: (json['ownerMannerTemp'] as num?)?.toDouble() ?? 36.5,
      ownerAddress: '우리 동네',
      isAvailable: (json['status'] as String? ?? 'AVAILABLE') == 'AVAILABLE',
      mapX: 0.2 + (numId % 6) * 0.12,
      mapY: 0.2 + ((numId ~/ 6) % 6) * 0.12,
    );
  }

  Map<String, dynamic> toCreateJson(int ownerId) => {
        'userId': ownerId,
        'category': category,
        'title': title,
        'description': description,
        'deposit': deposit,
        'pricePerDay': pricePerDay,
        'imageUrls': imageUrls.where((s) => s.isNotEmpty).toList(),
      };

  Item copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    int? pricePerDay,
    int? deposit,
    List<String>? imageUrls,
    String? ownerName,
    double? ownerMannerTemp,
    String? ownerAddress,
    bool? isAvailable,
    bool? isRented,
    DateTime? rentStartDate,
    DateTime? rentEndDate,
    double? mapX,
    double? mapY,
    String? beforeRentImage,
    String? afterRentImage,
    bool? isRentConfirmed,
  }) {
    return Item(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      pricePerDay: pricePerDay ?? this.pricePerDay,
      deposit: deposit ?? this.deposit,
      imageUrls: imageUrls ?? this.imageUrls,
      ownerName: ownerName ?? this.ownerName,
      ownerMannerTemp: ownerMannerTemp ?? this.ownerMannerTemp,
      ownerAddress: ownerAddress ?? this.ownerAddress,
      isAvailable: isAvailable ?? this.isAvailable,
      isRented: isRented ?? this.isRented,
      rentStartDate: rentStartDate ?? this.rentStartDate,
      rentEndDate: rentEndDate ?? this.rentEndDate,
      mapX: mapX ?? this.mapX,
      mapY: mapY ?? this.mapY,
      beforeRentImage: beforeRentImage ?? this.beforeRentImage,
      afterRentImage: afterRentImage ?? this.afterRentImage,
      isRentConfirmed: isRentConfirmed ?? this.isRentConfirmed,
    );
  }
}
