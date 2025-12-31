class Tiket {
  final int id;
  final String eventTitle;
  final String buyer;
  bool isApproved; // default false

  Tiket({
    required this.id,
    required this.eventTitle,
    required this.buyer,
    this.isApproved = false,
  });
}
