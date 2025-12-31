import 'package:flutter/material.dart';
import 'homescreen.dart'; 

const Color kPrimaryColor = Color(0xFF0A2A6B);

class AddEditEventScreen extends StatefulWidget {
  final EventModel? eventToEdit;

  const AddEditEventScreen({super.key, this.eventToEdit});

  @override
  State<AddEditEventScreen> createState() => _AddEditEventScreenState();
}

class _AddEditEventScreenState extends State<AddEditEventScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _dateController;
  late TextEditingController _locationController;
  late TextEditingController _descriptionController;
  
  bool _isSaving = false;
  bool _isBannerUploaded = false; // Simulasi status upload

  bool get isEditing => widget.eventToEdit != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: isEditing ? widget.eventToEdit!.title : '');
    _dateController = TextEditingController(text: isEditing ? widget.eventToEdit!.date : '');
    _locationController = TextEditingController(text: isEditing ? widget.eventToEdit!.location : '');
    _descriptionController = TextEditingController(text: isEditing ? 'Deskripsi lengkap tentang event ${widget.eventToEdit!.title}...' : '');
    
    // Kalau edit, anggap banner sudah ada
    if (isEditing) _isBannerUploaded = true;
  }

  Future<void> _saveEvent() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      
      // Simulasi loading 1 detik aja biar cepet
      await Future.delayed(const Duration(seconds: 1));

      // BUNGKUS DATA BARU
      final eventData = EventModel(
        // PENTING: Kalau Edit, ID JANGAN BERUBAH. Kalau Baru, Bikin ID Baru.
        id: isEditing ? widget.eventToEdit!.id : DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text,
        date: _dateController.text,
        location: _locationController.text,
        participantCount: isEditing ? widget.eventToEdit!.participantCount : 0,
      );

      setState(() => _isSaving = false);

      if (mounted) {
        // Kirim data balik ke Home
        Navigator.pop(context, eventData);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing ? 'Perubahan Disimpan!' : 'Event Diterbitkan!'),
            backgroundColor: kPrimaryColor,
          ),
        );
      }
    }
  }

  // --- LOGIKA TANGGAL BARU (SOLUSI TANGGAL RAPI) ---
  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        // Ganti tema date picker biar warnanya biru dongker
        return Theme(data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: kPrimaryColor)), child: child!);
      },
    );
    
    if (picked != null) {
      // Kita ubah angka bulan jadi Nama Bulan (Inggris) biar Home Screen GAK ERROR
      List<String> months = ["", "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
      
      // Format jadi: "27 Dec 2025"
      String formattedDate = "${picked.day} ${months[picked.month]} ${picked.year}";

      setState(() {
        _dateController.text = formattedDate; 
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Event' : 'Event Baru', style: const TextStyle(color: Colors.white)),
        backgroundColor: kPrimaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Banner Area
              GestureDetector(
                onTap: () => setState(() => _isBannerUploaded = !_isBannerUploaded),
                child: Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: _isBannerUploaded ? Colors.white : kPrimaryColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: kPrimaryColor.withOpacity(0.2)),
                    image: _isBannerUploaded 
                        ? const DecorationImage(
                            image: NetworkImage('https://via.placeholder.com/600x300/0A2A6B/FFFFFF?text=BANNER+EVENT'),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _isBannerUploaded ? null : const Center(child: Icon(Icons.add_photo_alternate, size: 50, color: kPrimaryColor)),
                ),
              ),
              const SizedBox(height: 24),

              // Form Inputs
              _buildInput('Nama Event', _titleController, Icons.event),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildInput('Tanggal', _dateController, Icons.calendar_today, readOnly: true, onTap: _selectDate)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildInput('Lokasi', _locationController, Icons.location_on)),
                ],
              ),
              const SizedBox(height: 16),
              _buildInput('Deskripsi', _descriptionController, Icons.description, maxLines: 4),
              const SizedBox(height: 32),

              // Tombol Simpan
              ElevatedButton(
                onPressed: _isSaving ? null : _saveEvent,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isSaving 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(isEditing ? 'Simpan Perubahan' : 'Terbitkan Event', style: const TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInput(String label, TextEditingController controller, IconData icon, {bool readOnly = false, VoidCallback? onTap, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: kPrimaryColor)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          onTap: onTap,
          maxLines: maxLines,
          validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: kPrimaryColor),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey[50],
          ),
        ),
      ],
    );
  }
}