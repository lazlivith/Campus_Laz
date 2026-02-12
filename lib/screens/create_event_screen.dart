import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:campus_life/services/data_service.dart';
import 'package:campus_life/models/evenement.dart';

class CreateEventScreen extends StatefulWidget {
  final Evenement? eventToEdit;
  const CreateEventScreen({super.key, this.eventToEdit});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final DataService _dataService = DataService();
  
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  XFile? _imageFile;
  Uint8List? _selectedImageBytes;
  bool _isFeatured = false;
  bool _isLoading = false;
  bool get _isEdit => widget.eventToEdit != null;

  @override
  void initState() {
    super.initState();
    final event = widget.eventToEdit;
    if (event != null) {
      _titleController.text = event.titre;
      _descriptionController.text = event.description ?? '';
      _locationController.text = event.lieu;
      _selectedDate = event.date;
      _selectedTime = TimeOfDay.fromDateTime(event.date);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
      maxWidth: 600,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _imageFile = image;
        _selectedImageBytes = bytes;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFFF9900),
              onPrimary: Colors.white,
              surface: Color(0xFF1E1E2C),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _selectTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFFF9900),
              onPrimary: Colors.white,
              surface: Color(0xFF1E1E2C),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _uploadEvent() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final baseDate = _selectedDate ?? DateTime.now();
      final time = _selectedTime ?? TimeOfDay.now();
      final eventDateTime = DateTime(
        baseDate.year,
        baseDate.month,
        baseDate.day,
        time.hour,
        time.minute,
      );

      if (_isEdit) {
        await _dataService.updateEvenement(
          widget.eventToEdit!.id,
          titre: _titleController.text,
          date: eventDateTime,
          lieu: _locationController.text.isNotEmpty ? _locationController.text : "À déterminer",
          description: _descriptionController.text,
          imagePath: _imageFile?.path,
          imageBytes: _selectedImageBytes,
        );
      } else {
        await _dataService.addEvenement(
          titre: _titleController.text,
          date: eventDateTime,
          lieu: _locationController.text.isNotEmpty ? _locationController.text : "À déterminer",
          description: _descriptionController.text,
          imagePath: _imageFile?.path,
          imageBytes: _selectedImageBytes,
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Widget TextField adapté au style Figma Dark
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    bool isRequired = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: Colors.white70)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: const Color(0xFFFF9900), size: 20),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
            hintText: "Saisir $label...",
            hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.white.withOpacity(0.05))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFFFF9900))),
          ),
          validator: isRequired ? (value) => (value == null || value.isEmpty) ? 'Champ requis' : null : null,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF11111E),
      appBar: AppBar(
        title: Text(_isEdit ? 'Modifier' : 'Nouvel Événement', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1E1E2C), Color(0xFF11111E)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Zone Image Glassmorphism
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 180,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
                    ),
                    child: _selectedImageBytes != null
                        ? ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.memory(_selectedImageBytes!, fit: BoxFit.cover))
                        : (_isEdit && widget.eventToEdit?.imageUrl != null)
                            ? ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.network(widget.eventToEdit!.imageUrl!, fit: BoxFit.cover))
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo_rounded, size: 40, color: const Color(0xFFFF9900).withOpacity(0.5)),
                                  const SizedBox(height: 10),
                                  const Text("Ajouter une image", style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w500)),
                                ],
                              ),
                  ),
                ),
                const SizedBox(height: 25),
                _buildTextField(controller: _titleController, label: 'Titre de l\'événement', icon: Icons.title, isRequired: true),
                const SizedBox(height: 20),
                _buildTextField(controller: _locationController, label: 'Lieu', icon: Icons.location_on, isRequired: true),
                const SizedBox(height: 20),
                _buildTextField(controller: _descriptionController, label: 'Description', icon: Icons.description, maxLines: 3),
                const SizedBox(height: 25),
                
                // Sélecteur de date Dark
                const Text("Date de l'événement", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: Colors.white70)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _selectDate(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(15)),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded, color: Color(0xFFFF9900), size: 20),
                        const SizedBox(width: 12),
                        Text(
                          _selectedDate == null ? 'Sélectionner une date' : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                          style: const TextStyle(color: Colors.white, fontSize: 15),
                        ),
                        const Spacer(),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white24),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Sélecteur d'heure
                const Text("Heure de l'événement", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: Colors.white70)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _selectTime(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(15)),
                    child: Row(
                      children: [
                        const Icon(Icons.access_time_rounded, color: Color(0xFFFF9900), size: 20),
                        const SizedBox(width: 12),
                        Text(
                          _selectedTime == null ? 'Sélectionner une heure' : _selectedTime!.format(context),
                          style: const TextStyle(color: Colors.white, fontSize: 15),
                        ),
                        const Spacer(),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white24),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
                Theme(
                  data: ThemeData(unselectedWidgetColor: Colors.white24),
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text("Mettre en avant", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                    value: _isFeatured,
                    activeColor: const Color(0xFFFF9900),
                    onChanged: (val) => setState(() => _isFeatured = val),
                  ),
                ),
                const SizedBox(height: 40),
                
                _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF9900)))
                    : ElevatedButton(
                        onPressed: _uploadEvent,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF9900),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          elevation: 0,
                        ),
                        child: Text(
                          _isEdit ? 'Mettre à jour l\'événement' : "Créer l'événement",
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}