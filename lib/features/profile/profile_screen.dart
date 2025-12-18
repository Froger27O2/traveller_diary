import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:traveller_diary/features/auth/user_provider.dart';
import 'package:traveller_diary/services/storage_service.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback onBack;

  const ProfileScreen({Key? key, required this.onBack}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Uint8List? _imageBytes;
  String? _networkImageUrl;
  bool _isUploading = false;

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _aboutController = TextEditingController(); // Це буде поле 'bio'

  final ImagePicker _picker = ImagePicker();
  final StorageService _storageService = StorageService();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Завантажуємо дані з провайдера, а не напряму з бази
  void _loadData() {
    final userProvider = context.read<UserProvider>();
    final user = userProvider.userProfile;
    
    if (user != null) {
      _usernameController.text = user['username'] ?? '';
      _emailController.text = user['email'] ?? '';
      _aboutController.text = user['bio'] ?? '';
      if (mounted) {
        setState(() {
          _networkImageUrl = user['avatarUrl'];
        });
      }
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() => _imageBytes = bytes);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error picking image')));
    }
  }

  Future<void> _saveProfile() async {
    if (_usernameController.text.trim().isEmpty) {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Username cannot be empty')));
       return;
    }

    setState(() => _isUploading = true);
    try {
      String? photoUrl = _networkImageUrl;

      // Якщо вибрали нове фото, вантажимо в Supabase
      if (_imageBytes != null) {
        final fileName = 'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
        photoUrl = await _storageService.uploadImage(_imageBytes!, 'avatars/$fileName');
      }

      // Формуємо дані для оновлення (ключі мають співпадати з UserProvider/Firestore)
      final Map<String, dynamic> updatedData = {
        'username': _usernameController.text.trim(),
        'email': _emailController.text.trim(),
        'bio': _aboutController.text.trim(),
        'avatarUrl': photoUrl,
      };

      // Оновлюємо через провайдер -> Це оновить UI на головному екрані
      await context.read<UserProvider>().updateProfile(updatedData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile saved successfully!')),
        );
        widget.onBack();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF15171E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Edit Profile', style: TextStyle(color: Colors.white)),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.grey),
            onPressed: widget.onBack,
          ),
        ],
      ),
      body: _isUploading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFEF8354)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: const Color(0xFF2A2D3E),
                      backgroundImage: _imageBytes != null
                          ? MemoryImage(_imageBytes!)
                          : (_networkImageUrl != null && _networkImageUrl!.isNotEmpty 
                              ? NetworkImage(_networkImageUrl!) as ImageProvider 
                              : null),
                      child: (_imageBytes == null && (_networkImageUrl == null || _networkImageUrl!.isEmpty))
                          ? const Icon(Icons.person, size: 60, color: Colors.white54)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text("Tap to change photo", style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 32),
                  _buildField("Username", _usernameController),
                  const SizedBox(height: 16),
                  _buildField("Email", _emailController),
                  const SizedBox(height: 16),
                  _buildField("About (Bio)", _aboutController, maxLines: 3),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEF8354),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text("Save Changes", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1F222E),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }
}