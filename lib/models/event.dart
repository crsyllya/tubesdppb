// models/event.dart
import 'dart:convert';
class EventModel {
  final int id;
  final String title;
  final String date;
  final String image;
  final String description;
  final String price;
  final String location;
  final int participantCount;
  bool isVerified;

  EventModel({
    required this.id,
    required this.title,
    required this.date,
    required this.image,
    required this.description,
    required this.price,
    required this.location,
    this.participantCount = 0,
    this.isVerified = false,
  });

  // Method copyWith untuk membuat salinan dengan nilai yang diperbarui
  EventModel copyWith({
    int? id,
    String? title,
    String? date,
    String? image,
    String? description,
    String? price,
    String? location,
    int? participantCount,
    bool? isVerified,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      image: image ?? this.image,
      description: description ?? this.description,
      price: price ?? this.price,
      location: location ?? this.location,
      participantCount: participantCount ?? this.participantCount,
      isVerified: isVerified ?? this.isVerified,
    );
  }

  // Method toMap untuk konversi ke Map (untuk JSON/database)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'date': date,
      'image': image,
      'description': description,
      'price': price,
      'location': location,
      'participantCount': participantCount,
      'isVerified': isVerified,
    };
  }

  // Factory constructor dari Map (dari JSON/database)
  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      // Menggunakan toString() dan parse agar aman jika tipe data dari JSON berbeda
      id: map['id'] is int ? map['id'] : int.tryParse(map['id'].toString()) ?? 0,
      title: map['title']?.toString() ?? '',
      date: map['date']?.toString() ?? '',
      image: map['image']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      price: map['price']?.toString() ?? '',
      location: map['location']?.toString() ?? '',
      // Pastikan nama key 'participantCount' sama dengan di Laravel (biasanya participant_count)
      participantCount: map['participantCount'] is int 
          ? map['participantCount'] 
          : int.tryParse(map['participantCount'].toString()) ?? 0,
      // Handle jika Laravel mengirim 1/0 atau true/false
      isVerified: map['isVerified'] == 1 || map['isVerified'] == true,
    );
  }

  // Method untuk JSON serialization
  String toJson() {
    return '''
    {
      "id": $id,
      "title": "$title",
      "date": "$date",
      "image": "$image",
      "description": "$description",
      "price": "$price",
      "location": "$location",
      "participantCount": $participantCount,
      "isVerified": $isVerified
    }
    ''';
  }

  // Factory constructor dari JSON
  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel.fromMap(json);
  }

  @override
  String toString() {
    return 'EventModel(id: $id, title: $title, date: $date, location: $location, isVerified: $isVerified)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EventModel &&
        other.id == id &&
        other.title == title &&
        other.date == date &&
        other.image == image &&
        other.description == description &&
        other.price == price &&
        other.location == location &&
        other.participantCount == participantCount &&
        other.isVerified == isVerified;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        date.hashCode ^
        image.hashCode ^
        description.hashCode ^
        price.hashCode ^
        location.hashCode ^
        participantCount.hashCode ^
        isVerified.hashCode;
  }
}