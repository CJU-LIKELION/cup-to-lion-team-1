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
