class Purchase {
  final String id;
  final String eventTitle;
  final String eventDate;
  final String eventLocation;
  final String eventImage;
  final String eventDescription;
  final int ticketQuantity;
  final String pricePerTicket;
  final int totalPrice;
  final DateTime purchaseDate;
  final String buyerName;
  final String buyerEmail;
  final String buyerPhone;
  final String status;

  Purchase({
    required this.id,
    required this.eventTitle,
    required this.eventDate,
    required this.eventLocation,
    required this.eventImage,
    required this.eventDescription,
    required this.ticketQuantity,
    required this.pricePerTicket,
    required this.totalPrice,
    required this.purchaseDate,
    required this.buyerName,
    required this.buyerEmail,
    required this.buyerPhone,
    this.status = 'Tiket Aktif',
  });

  // Convert to JSON for API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventTitle': eventTitle,
      'eventDate': eventDate,
      'eventLocation': eventLocation,
      'eventImage': eventImage,
      'eventDescription': eventDescription,
      'ticketQuantity': ticketQuantity,
      'pricePerTicket': pricePerTicket,
      'totalPrice': totalPrice,
      'purchaseDate': purchaseDate.toIso8601String(),
      'buyerName': buyerName,
      'buyerEmail': buyerEmail,
      'buyerPhone': buyerPhone,
      'status': status,
    };
  }

  // Create from JSON
  factory Purchase.fromJson(Map<String, dynamic> json) {
    return Purchase(
      id: json['id'] ?? '',
      eventTitle: json['eventTitle'] ?? '',
      eventDate: json['eventDate'] ?? '',
      eventLocation: json['eventLocation'] ?? '',
      eventImage: json['eventImage'] ?? '',
      eventDescription: json['eventDescription'] ?? '',
      ticketQuantity: json['ticketQuantity'] ?? 1,
      pricePerTicket: json['pricePerTicket'] ?? 'Rp0',
      totalPrice: json['totalPrice'] ?? 0,
      purchaseDate: json['purchaseDate'] != null
          ? DateTime.parse(json['purchaseDate'])
          : DateTime.now(),
      buyerName: json['buyerName'] ?? '',
      buyerEmail: json['buyerEmail'] ?? '',
      buyerPhone: json['buyerPhone'] ?? '',
      status: json['status'] ?? 'Tiket Aktif',
    );
  }
}