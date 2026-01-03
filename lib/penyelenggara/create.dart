import 'package:flutter/material.dart';
import '../service/api.dart';
import '../models/event.dart'; // Pastikan path model benar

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
  bool get isEditing => widget.eventToEdit != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: isEditing ? widget.eventToEdit!.title : '');
    _dateController = TextEditingController(text: isEditing ? widget.eventToEdit!.date : '');
    _locationController = TextEditingController(text: isEditing ? widget.eventToEdit!.location : '');
    _descriptionController = TextEditingController(text: isEditing ? 'Deskripsi event...' : '');
  }

  // 🔥 POST / PUT REQUEST: Simpan ke Server
  Future<void> _saveEvent() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      
      final Map<String, dynamic> data = {
        'title': _titleController.text,
        'date': _dateController.text,
        'location': _locationController.text,
        'description': _descriptionController.text,
      };

      bool success;
      if (isEditing) {
        success = await ApiService.updateEvent(widget.eventToEdit!.id, data);
      } else {
        success = await ApiService.createEvent(data);
      }

      setState(() => _isSaving = false);

      if (success) {
        if (mounted) {
          Navigator.pop(context, true); // Kirim true agar halaman depan refresh
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(isEditing ? 'Perubahan Disimpan!' : 'Event Diterbitkan!'), backgroundColor: Colors.green),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Gagal terhubung ke server"), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: kPrimaryColor)), child: child!),
    );
    if (picked != null) {
      List<String> months = ["", "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
      setState(() => _dateController.text = "${picked.day} ${months[picked.month]} ${picked.year}");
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
              ElevatedButton(
                onPressed: _isSaving ? null : _saveEvent,
                style: ElevatedButton.styleFrom(backgroundColor: kPrimaryColor, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: _isSaving ? const CircularProgressIndicator(color: Colors.white) : Text(isEditing ? 'Simpan Perubahan' : 'Terbitkan Event', style: const TextStyle(fontSize: 16, color: Colors.white)),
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
          controller: controller, readOnly: readOnly, onTap: onTap, maxLines: maxLines,
          validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
          decoration: InputDecoration(prefixIcon: Icon(icon, color: kPrimaryColor), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.grey[50]),
        ),
      ],
    );
  }
}