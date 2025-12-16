import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/features/admin/provider/admin_provider.dart';
import 'package:school_management_app/features/authentication/provider/auth_provider.dart';

// --- Custom Colors for Styling ---
const Color kPrimaryRed = Color(0xFFC62828); // Deep Red for high priority
const Color kAccentWhite = Color(0xFFFFFFFF);
const Color kInputFill = Color(0xFFF5F5F5); // Light Grey background for inputs
const Color kShadowColor = Color(0xFFBDBDBD);

class AnnouncementPostScreen extends StatefulWidget {
  const AnnouncementPostScreen({super.key});

  @override
  State<AnnouncementPostScreen> createState() => _AnnouncementPostScreenState();
}

class _AnnouncementPostScreenState extends State<AnnouncementPostScreen> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _content = '';
  bool _isPosting = false; // State to manage button loading

  Future<void> _postAnnouncement() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    _formKey.currentState!.save();

    setState(() {
      _isPosting = true;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);

    final success = await adminProvider.postAnnouncement(
      senderId: authProvider.currentUser!.id!,
      senderRole: authProvider.currentUser!.role,
      title: _title,
      content: _content,
    );

    if (mounted) {
      setState(() {
        _isPosting = false;
      });

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Announcement posted successfully!'), backgroundColor: Colors.green),
        );
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to post announcement.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // Helper function for premium input decoration
  InputDecoration _buildInputDecoration({required String labelText, IconData? icon}) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: const TextStyle(color: kPrimaryRed, fontWeight: FontWeight.w500),
      filled: true,
      fillColor: kInputFill,
      prefixIcon: icon != null ? Icon(icon, color: kPrimaryRed.withOpacity(0.7)) : null,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kPrimaryRed, width: 2.0),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 2.0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- PREMIUM APP BAR ---
      appBar: AppBar(
        title: const Text('Create New Announcement', style: TextStyle(color: kAccentWhite, fontWeight: FontWeight.w600)),
        backgroundColor: kPrimaryRed,
        elevation: 8,
      ),
      backgroundColor: kAccentWhite,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // --- Title Input ---
              TextFormField(
                style: const TextStyle(fontWeight: FontWeight.w500),
                decoration: _buildInputDecoration(labelText: 'Announcement Title', icon: Icons.campaign),
                maxLength: 100,
                onSaved: (value) => _title = value ?? '',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'The announcement title is required.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              // --- Content Input ---
              TextFormField(
                decoration: _buildInputDecoration(labelText: 'Content/Details'),
                maxLines: 8, // Increased lines for content readability
                maxLength: 500,
                onSaved: (value) => _content = value ?? '',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Announcement content cannot be empty.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 40),
              // --- Submit Button ---
              ElevatedButton.icon(
                onPressed: _isPosting ? null : _postAnnouncement, // Disable if posting
                icon: _isPosting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: kAccentWhite,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.send, color: kAccentWhite),
                label: Text(
                  _isPosting ? 'Broadcasting...' : 'Broadcast Announcement',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryRed,
                  foregroundColor: kAccentWhite,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}