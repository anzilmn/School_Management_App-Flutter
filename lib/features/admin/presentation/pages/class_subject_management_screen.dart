// lib/features/admin/presentation/pages/class_subject_management_screen.dart (PREMIUM DESIGN)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Hiding ClassModel and SubjectModel from admin_provider.dart import
import 'package:school_management_app/features/admin/provider/admin_provider.dart' hide ClassModel, SubjectModel; 

// The dedicated model imports should be the source of truth
import 'package:school_management_app/core/models/class_model.dart';
import 'package:school_management_app/core/models/subject_model.dart';

// --- Custom Colors for Styling ---
const Color kPrimaryAdmin = Color(0xFF3F51B5); // Indigo
const Color kAccentClass = Color(0xFF673AB7); // Deep Purple
const Color kAccentSubject = Color(0xFF009688); // Teal
const Color kBackground = Color(0xFFF5F5F5); // Light Grey
const Color kCardColor = Color(0xFFFFFFFF);

class ClassSubjectManagementScreen extends StatefulWidget {
  const ClassSubjectManagementScreen({super.key});

  @override
  State<ClassSubjectManagementScreen> createState() => _ClassSubjectManagementScreenState();
}

class _ClassSubjectManagementScreenState extends State<ClassSubjectManagementScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AdminProvider>(context, listen: false);
      provider.fetchAllData(); 
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- PREMIUM APP BAR ---
      appBar: AppBar(
        title: const Text('Classes & Subjects Management', style: TextStyle(color: kCardColor, fontWeight: FontWeight.w600)),
        backgroundColor: kPrimaryAdmin, // Indigo
        elevation: 4,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: kCardColor,
          labelColor: kCardColor,
          unselectedLabelColor: kCardColor.withOpacity(0.7),
          tabs: const [
            Tab(icon: Icon(Icons.class_), text: 'Classes'),
            Tab(icon: Icon(Icons.book), text: 'Subjects'),
          ],
        ),
      ),
      backgroundColor: kBackground,
      body: TabBarView(
        controller: _tabController,
        children: const [
          ClassManagementTab(),
          SubjectManagementTab(),
        ],
      ),
    );
  }
}

// ===============================================
// CLASS MANAGEMENT TAB
// ===============================================

class ClassManagementTab extends StatefulWidget {
  const ClassManagementTab({super.key});

  @override
  State<ClassManagementTab> createState() => _ClassManagementTabState();
}

class _ClassManagementTabState extends State<ClassManagementTab> {
  final _classNameController = TextEditingController();
  int? _selectedTeacherId; // For Class Teacher assignment

  @override
  void dispose() {
    _classNameController.dispose();
    super.dispose();
  }

  // Helper function for premium input decoration
  InputDecoration _buildInputDecoration(String labelText) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: const TextStyle(color: kAccentClass),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: kAccentClass, width: 2.0),
      ),
    );
  }

  void _showClassDialog(BuildContext context, AdminProvider provider, {ClassModel? classToEdit}) {
    final bool isEditing = classToEdit != null;
    final String dialogTitle = isEditing ? 'Edit Class: ${classToEdit!.name}' : 'Add New Class';

    final teachers = provider.getUsersByRole('teacher');

    // Set initial state
    _classNameController.text = isEditing ? classToEdit!.name : '';
    _selectedTeacherId = isEditing ? classToEdit!.classTeacherId : null;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateInDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              title: Text(dialogTitle, style: const TextStyle(color: kPrimaryAdmin, fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _classNameController,
                      decoration: _buildInputDecoration('Class Name (e.g., Class 1, Grade 5)'),
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<int>(
                      decoration: _buildInputDecoration('Assign Class Teacher (Optional)'),
                      value: _selectedTeacherId,
                      items: [
                        const DropdownMenuItem<int>(
                          value: null,
                          child: Text('Unassigned', style: TextStyle(color: Colors.grey)),
                        ),
                        ...teachers.map((teacher) => DropdownMenuItem<int>(
                          value: teacher.id!,
                          child: Text(teacher.name),
                        )),
                      ],
                      onChanged: (newValue) {
                        setStateInDialog(() { 
                          _selectedTeacherId = newValue;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kAccentClass,
                    foregroundColor: kCardColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(isEditing ? 'Save Changes' : 'Add Class', style: const TextStyle(fontWeight: FontWeight.bold)),
                  onPressed: () async {
                    if (_classNameController.text.isNotEmpty) {
                        bool success = false;
                        if (isEditing) {
                          success = await provider.updateClass(
                            classId: classToEdit!.id,
                            name: _classNameController.text,
                            classTeacherId: _selectedTeacherId,
                          );
                        } else {
                          success = await provider.addClass(
                            name: _classNameController.text,
                            classTeacherId: _selectedTeacherId,
                          );
                        }

                        if (success) {
                          if (mounted) Navigator.of(dialogContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Class ${isEditing ? 'updated' : 'added'} successfully!'), 
                              backgroundColor: kAccentClass,
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Failed to perform operation (Name may be duplicate).'), backgroundColor: Colors.red),
                          );
                        }
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDeleteClassDialog(BuildContext context, AdminProvider provider, ClassModel classToDelete) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text('Confirm Deletion', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          content: Text('Are you sure you want to delete the class "${classToDelete.name}"? This action cannot be undone.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: kPrimaryAdmin)),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () async {
                final success = await provider.deleteClass(classToDelete.id); 
                if (success) {
                  if (mounted) Navigator.of(dialogContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Class deleted successfully!'), backgroundColor: kAccentClass),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Failed to delete class.'), backgroundColor: Colors.red),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          // --- ADD NEW CLASS BUTTON (Styled) ---
          child: ElevatedButton.icon(
            icon: const Icon(Icons.add_home_work, color: kCardColor),
            label: const Text('Add New Class', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: kCardColor)),
            onPressed: () => _showClassDialog(context, adminProvider),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: kAccentClass, // Deep Purple for Class actions
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 4,
            ),
          ),
        ),

        // Class List
        Expanded(
          child: adminProvider.isLoading
              ? const Center(child: CircularProgressIndicator(color: kPrimaryAdmin))
              : adminProvider.classes.isEmpty
                ? const Center(child: Text('No classes found. Add one to begin.', style: TextStyle(color: Colors.grey, fontSize: 16)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                    itemCount: adminProvider.classes.length,
                    itemBuilder: (context, index) {
                      final classItem = adminProvider.classes[index]; 
                      
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: kAccentClass.withOpacity(0.1),
                            child: const Icon(Icons.class_, color: kAccentClass), // Deep Purple icon
                          ),
                          title: Text(classItem.name, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF333333))),
                          subtitle: Text('Class Teacher: ${classItem.classTeacherName ?? 'N/A'}', style: TextStyle(color: Colors.grey.shade600)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: kAccentClass, size: 20),
                                tooltip: 'Edit Class',
                                onPressed: () => _showClassDialog(context, adminProvider, classToEdit: classItem),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                tooltip: 'Delete Class',
                                onPressed: () => _showDeleteClassDialog(context, adminProvider, classItem),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
        ),
      ],
    );
  }
}

// ===============================================
// SUBJECT MANAGEMENT TAB
// ===============================================

class SubjectManagementTab extends StatefulWidget {
  const SubjectManagementTab({super.key});

  @override
  State<SubjectManagementTab> createState() => _SubjectManagementTabState();
}

class _SubjectManagementTabState extends State<SubjectManagementTab> {
  final _subjectNameController = TextEditingController();
  int? _selectedTeacherId; // For Subject Teacher assignment (REQUIRED)

  @override
  void dispose() {
    _subjectNameController.dispose();
    super.dispose();
  }

  // Helper function for premium input decoration
  InputDecoration _buildInputDecoration(String labelText) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: const TextStyle(color: kAccentSubject),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: kAccentSubject, width: 2.0),
      ),
    );
  }

  void _showSubjectDialog(BuildContext context, AdminProvider provider, {SubjectModel? subjectToEdit}) {
    final bool isEditing = subjectToEdit != null;
    final String dialogTitle = isEditing ? 'Edit Subject: ${subjectToEdit!.name}' : 'Add New Subject';

    final teachers = provider.getUsersByRole('teacher');

    // Set initial state
    _subjectNameController.text = isEditing ? subjectToEdit!.name : '';
    _selectedTeacherId = isEditing ? subjectToEdit!.teacherId : null;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateInDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              title: Text(dialogTitle, style: const TextStyle(color: kPrimaryAdmin, fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _subjectNameController,
                      decoration: _buildInputDecoration('Subject Name (e.g., Math, History)'),
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<int>(
                      decoration: _buildInputDecoration('Assign Subject Teacher (Required)'),
                      value: _selectedTeacherId,
                      items: [
                        // Subject teacher is required, so no 'null' option here.
                        ...teachers.map((teacher) => DropdownMenuItem<int>(
                          value: teacher.id!,
                          child: Text(teacher.name),
                        )),
                      ],
                      onChanged: (newValue) {
                        setStateInDialog(() {
                          _selectedTeacherId = newValue;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kAccentSubject, // Teal for Subject actions
                    foregroundColor: kCardColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(isEditing ? 'Save Changes' : 'Add Subject', style: const TextStyle(fontWeight: FontWeight.bold)),
                  onPressed: () async {
                    if (_subjectNameController.text.isNotEmpty && _selectedTeacherId != null) {
                        bool success = false;
                        if (isEditing) {
                            success = await provider.updateSubject(
                            subjectId: subjectToEdit!.id,
                            name: _subjectNameController.text,
                            teacherId: _selectedTeacherId!,
                          );
                        } else {
                            success = await provider.addSubject(
                            name: _subjectNameController.text,
                            teacherId: _selectedTeacherId!,
                          );
                        }

                        if (success) {
                          if (mounted) Navigator.of(dialogContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Subject ${isEditing ? 'updated' : 'added'} successfully!'),
                              backgroundColor: kAccentSubject,
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Failed to perform operation (Name may be duplicate).'), backgroundColor: Colors.red),
                          );
                        }
                    } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter a name and select a teacher.'), backgroundColor: Colors.orange),
                        );
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDeleteSubjectDialog(BuildContext context, AdminProvider provider, SubjectModel subjectToDelete) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text('Confirm Deletion', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          content: Text('Are you sure you want to delete the subject "${subjectToDelete.name}"? This action cannot be undone.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: kPrimaryAdmin)),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () async {
                final success = await provider.deleteSubject(subjectToDelete.id); 
                if (success) {
                  if (mounted) Navigator.of(dialogContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Subject deleted successfully!'), backgroundColor: kAccentSubject),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Failed to delete subject.'), backgroundColor: Colors.red),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          // --- ADD NEW SUBJECT BUTTON (Styled) ---
          child: ElevatedButton.icon(
            icon: const Icon(Icons.post_add, color: kCardColor),
            label: const Text('Add New Subject', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: kCardColor)),
            onPressed: () => _showSubjectDialog(context, adminProvider),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: kAccentSubject, // Teal for Subject actions
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 4,
            ),
          ),
        ),

        // Subject List
        Expanded(
          child: adminProvider.isLoading
              ? const Center(child: CircularProgressIndicator(color: kPrimaryAdmin))
              : adminProvider.subjects.isEmpty
                ? const Center(child: Text('No subjects found. Add one to begin.', style: TextStyle(color: Colors.grey, fontSize: 16)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                    itemCount: adminProvider.subjects.length,
                    itemBuilder: (context, index) {
                      final subjectItem = adminProvider.subjects[index];
                      
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: kAccentSubject.withOpacity(0.1),
                            child: const Icon(Icons.menu_book, color: kAccentSubject), // Teal icon
                          ),
                          title: Text(subjectItem.name, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF333333))),
                          subtitle: Text('Assigned Teacher: ${subjectItem.teacherName ?? 'N/A'}', style: TextStyle(color: Colors.grey.shade600)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: kAccentSubject, size: 20),
                                tooltip: 'Edit Subject',
                                onPressed: () => _showSubjectDialog(context, adminProvider, subjectToEdit: subjectItem),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                tooltip: 'Delete Subject',
                                onPressed: () => _showDeleteSubjectDialog(context, adminProvider, subjectItem),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
        ),
      ],
    );
  }
}
