import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:traveller_diary/features/trips/trips_provider.dart';
import 'package:traveller_diary/services/storage_service.dart';

class AddEditTripDialog extends StatefulWidget {
  final Map<String, dynamic>? trip;

  const AddEditTripDialog({Key? key, this.trip}) : super(key: key);

  @override
  State<AddEditTripDialog> createState() => _AddEditTripDialogState();
}

class _AddEditTripDialogState extends State<AddEditTripDialog> {
  final _formKey = GlobalKey<FormState>();
  final StorageService _storageService = StorageService();
  final ImagePicker _picker = ImagePicker();

  Uint8List? _imageBytes;
  bool _isUploading = false;

  late TextEditingController _titleController;
  late TextEditingController _locationController;
  late TextEditingController _startDateController;
  late TextEditingController _endDateController;
  late TextEditingController _descController;

  DateTime? _selectedStart;
  DateTime? _selectedEnd;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.trip?['title']?.toString() ?? '');
    _locationController = TextEditingController(text: widget.trip?['location']?.toString() ?? '');
    _descController = TextEditingController(text: widget.trip?['description']?.toString() ?? '');
    
    String startDateStr = '';
    String endDateStr = '';
    
    if (widget.trip?['dateRange'] != null) {
      final parts = widget.trip!['dateRange'].toString().split(' - ');
      if (parts.isNotEmpty) {
        startDateStr = parts[0];
        try {
          final d = startDateStr.split('.');
          if (d.length == 3) _selectedStart = DateTime(int.parse(d[2]), int.parse(d[1]), int.parse(d[0]));
        } catch (_) {}
      }
      if (parts.length > 1) {
        endDateStr = parts[1];
        try {
          final d = endDateStr.split('.');
          if (d.length == 3) _selectedEnd = DateTime(int.parse(d[2]), int.parse(d[1]), int.parse(d[0]));
        } catch (_) {}
      }
    }
    
    _startDateController = TextEditingController(text: startDateStr);
    _endDateController = TextEditingController(text: endDateStr);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _imageBytes = bytes;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error picking image')));
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final firstDate = isStart ? DateTime(2000) : (_selectedStart ?? DateTime(2000));
    final initialDate = isStart 
        ? (_selectedStart ?? DateTime.now()) 
        : (_selectedEnd ?? (_selectedStart ?? DateTime.now()));

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFEF8354),
              onPrimary: Colors.white,
              surface: Color(0xFF1F222E),
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: const Color(0xFF15171E),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final formattedDate = "${picked.day.toString().padLeft(2, '0')}.${picked.month.toString().padLeft(2, '0')}.${picked.year}";
      setState(() {
        if (isStart) {
          _selectedStart = picked;
          _startDateController.text = formattedDate;
          if (_selectedEnd != null && _selectedStart!.isAfter(_selectedEnd!)) {
            _selectedEnd = null;
            _endDateController.clear();
          }
        } else {
          _selectedEnd = picked;
          _endDateController.text = formattedDate;
        }
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedStart != null && _selectedEnd != null) {
      if (_selectedEnd!.isBefore(_selectedStart!)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('End date cannot be before start date'), backgroundColor: Colors.red),
        );
        return;
      }
    }

    setState(() => _isUploading = true);

    try {
      String imageUrl = widget.trip?['imageUrl']?.toString() ?? 'https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1';

      if (_imageBytes != null) {
        final fileName = 'trip_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final url = await _storageService.uploadImage(_imageBytes!, 'trip_images/$fileName');
        if (url != null) imageUrl = url;
      }

      String dateRange = _startDateController.text;
      if (_endDateController.text.isNotEmpty) {
        dateRange += ' - ${_endDateController.text}';
      }

      final Map<String, dynamic> tripData = {
        'title': _titleController.text.trim(),
        'location': _locationController.text.trim(),
        'dateRange': dateRange,
        'description': _descController.text.trim(),
        'imageUrl': imageUrl,
        'entries': widget.trip?['entries']?.toString() ?? '0 Entries',
        'photos': widget.trip?['photos']?.toString() ?? '0 Photos',
      };

      if (widget.trip == null) {
        await context.read<TripsProvider>().addTrip(tripData);
      } else {
        await context.read<TripsProvider>().updateTrip(widget.trip!['id'], tripData);
      }

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? placeholder,
    int maxLines = 1,
    IconData? icon,
    bool isOptional = false,
    bool readOnly = false,
    VoidCallback? onTap,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          readOnly: readOnly,
          onTap: onTap,
          style: const TextStyle(color: Colors.white),
          validator: validator ?? (value) {
            if (isOptional) return null;
            if (value == null || value.trim().isEmpty) return 'Field is required';
            return null;
          },
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
            filled: true,
            fillColor: const Color(0xFF1F222E),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEF8354), width: 1)),
            errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.redAccent, width: 1)),
            suffixIcon: icon != null 
                ? Icon(icon, color: Colors.grey[400], size: 20) 
                : null,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentImageUrl = widget.trip?['imageUrl']?.toString();
    
    return Dialog(
      backgroundColor: const Color(0xFF15171E),
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min, // Це важливо для Dialog + SingleChildScrollView
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.trip == null ? 'Add New Trip' : 'Edit Trip', 
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, color: Colors.grey),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F222E),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white10),
                        image: _imageBytes != null
                            ? DecorationImage(
                                image: MemoryImage(_imageBytes!),
                                fit: BoxFit.cover,
                              )
                            : (currentImageUrl != null && currentImageUrl.startsWith('http'))
                                ? DecorationImage(
                                    image: NetworkImage(currentImageUrl),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                      ),
                      child: (_imageBytes == null && currentImageUrl == null)
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.add_a_photo, color: Colors.grey, size: 32),
                                SizedBox(height: 8),
                                Text('Tap to upload cover', style: TextStyle(color: Colors.grey, fontSize: 12)),
                              ],
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 24),

                  _buildTextField(
                    label: 'Trip Title', 
                    controller: _titleController, 
                    placeholder: 'e.g., Summer in Barcelona',
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return 'Title is required';
                      if (value.trim().length < 3) return 'Title must be at least 3 characters';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  _buildTextField(
                    label: 'Location', 
                    controller: _locationController, 
                    placeholder: 'e.g., Barcelona, Spain',
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return 'Location is required';
                      if (value.trim().length < 2) return 'Location is too short';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // ВИПРАВЛЕНО: Row з Flexible замість Expanded (щоб уникнути overflow)
                  Row(
                    children: [
                      Flexible(
                        flex: 1,
                        child: _buildTextField(
                          label: 'Start Date', 
                          controller: _startDateController, 
                          placeholder: 'dd.mm.yyyy', 
                          icon: Icons.calendar_today_outlined,
                          readOnly: true,
                          onTap: () => _selectDate(context, true),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Flexible(
                        flex: 1,
                        child: _buildTextField(
                          label: 'End Date', 
                          controller: _endDateController, 
                          placeholder: 'dd.mm.yyyy', 
                          icon: Icons.calendar_today_outlined,
                          readOnly: true,
                          onTap: () => _selectDate(context, false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  _buildTextField(
                    label: 'Description', 
                    controller: _descController, 
                    placeholder: 'Tell us about your trip...', 
                    maxLines: 4,
                    isOptional: true,
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isUploading ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEF8354),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: _isUploading 
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Save Changes', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}