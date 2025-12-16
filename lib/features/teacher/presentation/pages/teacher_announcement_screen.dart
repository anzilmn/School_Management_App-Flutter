// lib/features/teacher/presentation/pages/teacher_announcement_screen.dart (PREMIUM DESIGN)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/core/models/class_model.dart';
import 'package:school_management_app/features/teacher/provider/teacher_provider.dart';

// --- Theme Colors (Consistent with Teacher Portal) ---
const Color kTeacherPrimaryColor = Color(0xFF004D40); // Dark Teal
const Color kAnnouncementColor = Color(0xFFFBC02D); // Amber/Warning Color

class TeacherAnnouncementScreen extends StatefulWidget {
  const TeacherAnnouncementScreen({super.key});

  @override
  State<TeacherAnnouncementScreen> createState() =>
      _TeacherAnnouncementScreenState();
}

class _TeacherAnnouncementScreenState extends State<TeacherAnnouncementScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  
  ClassModel? _selectedClass;
  bool _postToAllClasses = true;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _submitAnnouncement() async {
    if (!_postToAllClasses && _selectedClass == null) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a target class or enable "All Classes".')),
      );
      return;
    }
    
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = Provider.of<TeacherProvider>(context, listen: false);
    
    List<int> targetClassIds = [];

    if (_postToAllClasses) {
      targetClassIds = provider.assignedClasses.map((c) => c.id).toList();
    } else if (_selectedClass != null) {
      targetClassIds.add(_selectedClass!.id);
    } 

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Posting announcement...')),
    );

    final success = await provider.postAnnouncement(
      title: _titleController.text,
      content: _contentController.text,
      classIds: targetClassIds,
    );

    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Announcement posted successfully!')),
        );
        // Clear fields upon success
        _titleController.clear();
        _contentController.clear();
        setState(() {
          _selectedClass = null; 
          _postToAllClasses = true;
        });
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to post announcement. Please try again.')),
        );
      }
    }
  }

  // Helper method for consistent input decoration
  InputDecoration _getInputDecoration(String label, {IconData? icon}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon != null ? Icon(icon, color: kTeacherPrimaryColor.withOpacity(0.7)) : null,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: kTeacherPrimaryColor, width: 2),
      ),
      filled: true,
      fillColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post Announcement'),
        backgroundColor: kTeacherPrimaryColor,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Consumer<TeacherProvider>(
        builder: (context, teacherProvider, child) {
          
          if (teacherProvider.assignedClasses.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_outline, size: 50, color: Colors.redAccent),
                    SizedBox(height: 10),
                    Text(
                      'Access Denied',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.redAccent),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'You are not assigned to any classes by the Administration. Announcements can only be posted to your assigned classes.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Target Audience Section ---
                  Text(
                    'Target Audience',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: kTeacherPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Post to All Classes Checkbox
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: kAnnouncementColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: kAnnouncementColor.withOpacity(0.5)),
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          value: _postToAllClasses,
                          activeColor: kAnnouncementColor,
                          onChanged: (bool? value) {
                            setState(() {
                              _postToAllClasses = value ?? false;
                              if (_postToAllClasses) {
                                _selectedClass = null; // Clear single selection
                              }
                            });
                          },
                        ),
                        const Text('Post to ALL My Assigned Classes (Recommended)', style: TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 15),
                  const Center(child: Text('OR', style: TextStyle(color: Colors.grey))),
                  const SizedBox(height: 15),

                  // Specific Class Selector (Enabled only if not posting to all)
                  AbsorbPointer(
                    absorbing: _postToAllClasses,
                    child: DropdownButtonFormField<ClassModel>(
                      decoration: _getInputDecoration('Select a Specific Class', icon: Icons.group),
                      isExpanded: true,
                      value: _selectedClass,
                      items: teacherProvider.assignedClasses.map((ClassModel classModel) {
                        return DropdownMenuItem<ClassModel>(
                          value: classModel,
                          child: Text(classModel.name),
                        );
                      }).toList(),
                      onChanged: _postToAllClasses ? null : (ClassModel? newClass) {
                        setState(() {
                          _selectedClass = newClass;
                        });
                      },
                      validator: (value) {
                        if (!_postToAllClasses && value == null) {
                          return 'Please select a class to target.';
                        }
                        return null;
                      },
                    ),
                  ),

                  const Divider(height: 40),

                  // --- Announcement Content Section ---
                  Text(
                    'Announcement Details',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: kTeacherPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Title Field
                  TextFormField(
                    controller: _titleController,
                    decoration: _getInputDecoration('Title (e.g., Homework Due)', icon: Icons.subject),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Title cannot be empty.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // Content Field
                  TextFormField(
                    controller: _contentController,
                    maxLines: 7,
                    decoration: _getInputDecoration('Message Content', icon: Icons.message),
                    textAlignVertical: TextAlignVertical.top, // Align hint to top
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Message content cannot be empty.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 40),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: teacherProvider.isLoading ? null : _submitAnnouncement,
                      icon: teacherProvider.isLoading
                          ? const SizedBox(
                              width: 20, 
                              height: 20, 
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                            )
                          : const Icon(Icons.send),
                      label: Text(teacherProvider.isLoading ? 'Posting...' : 'Post Announcement'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kTeacherPrimaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 5,
                        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}