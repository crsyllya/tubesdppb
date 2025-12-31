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
      id: map['id'] as int,
      title: map['title'] as String,
      date: map['date'] as String,
      image: map['image'] as String,
      description: map['description'] as String,
      price: map['price'] as String,
      location: map['location'] as String,
      participantCount: map['participantCount'] as int? ?? 0,
      isVerified: map['isVerified'] as bool? ?? false,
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
  factory EventModel.fromJson(String json) {
    final map = jsonDecode(json) as Map<String, dynamic>;
    return EventModel.fromMap(map);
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