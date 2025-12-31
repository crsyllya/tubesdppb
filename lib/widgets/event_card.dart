import 'package:flutter/material.dart';
import '../models/event.dart';

const kPrimaryColor = Color(0xFF0A2A6B);

class EventCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onViewDetail;
  final VoidCallback onAddWishlist;
  final VoidCallback? onBuyTicket;
  final Color textColor;

  const EventCard({
    super.key,
    required this.event,
    required this.onViewDetail,
    required this.onAddWishlist,
    this.onBuyTicket,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner gambar
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.network(
              event.image.isNotEmpty
                  ? event.image
                  : 'https://source.unsplash.com/400x300/?event',
              width: double.infinity,
              height: 140,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 140,
                color: Colors.grey[300],
                child: const Icon(Icons.broken_image, size: 40, color: Colors.grey),
              ),
            ),
          ),

          // Konten
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // JUDUL EVENT — warna hitam
                  Text(
                    event.title,
                    style: const TextStyle(
                      color: Colors.black,   // <-- Sesuai permintaan
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 4),

                  // Tanggal & Lokasi
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(event.date,
                          style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      const SizedBox(width: 10),
                      const Icon(Icons.location_on, size: 12, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          event.location,
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  // Deskripsi
                  Expanded(
                    child: Text(
                      event.description,
                      style: const TextStyle(fontSize: 12, color: Colors.black87),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  const SizedBox(height: 4),

                  // Harga
                  Text(
                    event.price,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Tombol
                  Row(
                    children: [
                      // DETAIL (utama)
                      Expanded(
                        child: ElevatedButton(
                          onPressed: onViewDetail,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimaryColor, // <-- warna biru utama
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            "Detail",
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),

                      const SizedBox(width: 4),

                      // BELI TIKET (opsional)
                      if (onBuyTicket != null)
                        Expanded(
                          child: ElevatedButton(
                            onPressed: onBuyTicket,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kPrimaryColor, // <-- sama biru utama
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              "Beli Tiket",
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),

                      const SizedBox(width: 4),

                      // WISHLIST
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.red[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: IconButton(
                          onPressed: onAddWishlist,
                          icon: const Icon(
                            Icons.favorite_border,
                            size: 16,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
