import 'package:tubesdppb/models/event.dart';
import 'package:tubesdppb/models/tiket.dart';
import 'package:tubesdppb/models/purchase.dart';

// Data wishlist dan riwayat (tetap seperti sebelumnya)
List<EventModel> riwayatPembelian = [];

// Data purchase lengkap dengan detail pembeli
List<Purchase> purchaseHistory = [];

// Simulasi user login
String currentUser = "citra@example.com";

// Wishlist pengunjung
List<EventModel> wishlist = [];

// Semua tiket
List<Tiket> allTickets = [];

// Auto setting untuk event
bool defaultVerifiedStatus = false; 
const String defaultImageFallback = "https://source.unsplash.com/800x500/?event";

// Data semua event
List<EventModel> allEvents = [
  EventModel(
    id: 1,
    title: 'Konser Musik Jazz Malam',
    description: 'Nikmati malam spesial dengan alunan musik jazz dari musisi terbaik tanah air. Acara ini menampilkan berbagai genre jazz klasik dan modern yang akan membuat malam Anda tak terlupakan.',
    date: '15 Desember 2024, 19:00 WIB',
    location: 'Gedung Kesenian Jakarta',
    image:  'https://images.unsplash.com/photo-1511192336575-5a79af67a629?w=800&h=600&fit=crop',
    price: 'Rp 150.000',
    participantCount: 200,
    isVerified: false,
  ),
  EventModel(
    id: 2,
    title: 'Workshop Flutter Development',
    description: 'Belajar membuat aplikasi mobile dengan Flutter dari dasar hingga mahir. Workshop ini akan dibimbing oleh praktisi berpengalaman di bidang mobile development.',
    date: '20 Desember 2024, 09:00 WIB',
    location: 'Coworking Space TechHub',
    image: 'https://picsum.photos/800/500?random=2',
    price: 'Rp 200.000',
    participantCount: 50,
    isVerified: false,
  ),
  EventModel(
    id: 3,
    title: 'Festival Kuliner Nusantara',
    description: 'Jelajahi kekayaan kuliner Indonesia dari Sabang sampai Merauke. Berbagai stand makanan tradisional dan modern akan memanjakan lidah Anda.',
    date: '22 Desember 2024, 10:00 WIB',
    location: 'Lapangan Banteng, Jakarta Pusat',
    image: 'https://picsum.photos/800/500?random=3',
    price: 'Gratis',
    participantCount: 1000,
    isVerified: true,
  ),
  EventModel(
    id: 4,
    title: 'Seminar Kewirausahaan Digital',
    description: 'Pelajari strategi membangun bisnis digital di era modern. Seminar ini menghadirkan para pengusaha sukses yang akan berbagi pengalaman dan tips mereka.',
    date: '25 Desember 2024, 13:00 WIB',
    location: 'Hotel Grand Hyatt Jakarta',
    image: 'https://picsum.photos/800/500?random=4',
    price: 'Rp 100.000',
    participantCount: 150,
    isVerified: true,
  ),
  EventModel(
    id: 5,
    title: 'Pertunjukan Seni Teater',
    description: 'Saksikan drama musikal spektakuler yang menggabungkan seni teater, musik, dan tari. Pertunjukan ini hasil kolaborasi seniman terbaik Indonesia.',
    date: '28 Desember 2024, 19:30 WIB',
    location: 'Teater Jakarta, Taman Ismail Marzuki',
    image: 'https://picsum.photos/800/500?random=5',
    price: 'Rp 250.000',
    participantCount: 300,
    isVerified: false,
  ),
  EventModel(
    id: 6,
    title: 'Turnamen E-Sports Mobile Legends',
    description: 'Kompetisi Mobile Legends tingkat nasional dengan total hadiah ratusan juta rupiah. Daftarkan tim Anda sekarang!',
    date: '30 Desember 2024, 10:00 WIB',
    location: 'Arena E-Sports Jakarta',
    image: 'https://picsum.photos/800/500?random=6',
    price: 'Rp 500.000/tim',
    participantCount: 32,
    isVerified: true,
  ),
  EventModel(
    id: 7,
    title: 'Pameran Seni Lukis Kontemporer',
    description: 'Pameran karya seni lukis dari seniman kontemporer Indonesia. Lebih dari 50 karya akan dipamerkan selama 2 minggu.',
    date: '2 Januari 2025, 10:00 WIB',
    location: 'Galeri Nasional Indonesia',
    image: 'https://picsum.photos/800/500?random=7',
    price: 'Rp 25.000',
    participantCount: 500,
    isVerified: false,
  ),
  EventModel(
    id: 8,
    title: 'Charity Run 10K',
    description: 'Lari amal untuk membantu anak-anak kurang mampu. Seluruh hasil pendaftaran akan disumbangkan untuk pendidikan anak.',
    date: '5 Januari 2025, 06:00 WIB',
    location: 'Senayan, Jakarta',
    image: 'https://images.unsplash.com/photo-1506157786151-b8491531f063?w=800&h=600&fit=crop',
    price: 'Rp 150.000',
    participantCount: 800,
    isVerified: true,
  ),
];

// Helper function untuk mendapatkan event by ID
EventModel? getEventById(int id) {
  try {
    return allEvents.firstWhere((event) => event.id == id);
  } catch (e) {
    return null;
  }
}

// Helper function untuk menambahkan event baru
void addNewEvent(EventModel newEvent) {
  allEvents.add(newEvent);
}

// Helper function untuk menghapus event
void removeEvent(int id) {
  allEvents.removeWhere((event) => event.id == id);
}