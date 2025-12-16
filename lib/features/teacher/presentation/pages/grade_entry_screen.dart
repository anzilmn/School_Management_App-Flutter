import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/core/models/class_model.dart';
import 'package:school_management_app/core/models/subject_model.dart';
import 'package:school_management_app/features/teacher/provider/teacher_provider.dart';

// Custom Colors for Theming
const Color kGradeAccentColor = Color(0xFFE64A19); // Deep Orange
const Color kTeacherPrimaryColor = Color(0xFF004D40); // Dark Teal

class GradeEntryScreen extends StatefulWidget {
  const GradeEntryScreen({super.key});

  @override
  State<GradeEntryScreen> createState() => _GradeEntryScreenState();
}

class _GradeEntryScreenState extends State<GradeEntryScreen> {
  // We keep the GlobalKey for validation and final save() check
  final _formKey = GlobalKey<FormState>();
  
  ClassModel? _selectedClass;
  SubjectModel? _selectedSubject;
  int _maxScore = 100;
  
  // Flag to manage the initial load of students
  bool _hasFetchedStudents = false;

  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<TeacherProvider>(context, listen: false);
      
      // 1. Set initial selected class/subject if available
      if (provider.assignedClasses.isNotEmpty && _selectedClass == null) {
        _selectedClass = provider.assignedClasses.first;
      }
      if (provider.assignedSubjects.isNotEmpty && _selectedSubject == null) {
        _selectedSubject = provider.assignedSubjects.first;
      }

      // 2. Load students AND existing grades immediately on first load
      if (_selectedClass != null && _selectedSubject != null && !_hasFetchedStudents) {
        setState(() {
          _fetchGrades(_selectedClass!.id, _selectedSubject!.id);
        });
      }
    });
  }

  // Helper function to fetch students AND populate existing grades
  void _fetchGrades(int classId, int subjectId) {
    Provider.of<TeacherProvider>(context, listen: false)
        .fetchGradesForClassAndSubject(classId, subjectId);
    _hasFetchedStudents = true;
  }

  Future<void> _saveGrades() async {
    if (_selectedSubject == null || _selectedClass == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select both a class and a subject.')),
      );
      return;
    }
    
    // Validate all fields first
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please correct invalid scores.')),
      );
      return;
    }
    
    // NOTE: Because we are using onChanged in the GradeEntryTile now, 
    // calling save() here is technically redundant for updating the model state,
    // but we keep it for good practice to ensure final state capture.
    _formKey.currentState!.save(); 

    final provider = Provider.of<TeacherProvider>(context, listen: false);

    final success = await provider.saveGrades(
      subjectId: _selectedSubject!.id, 
      maxScore: _maxScore,
    );

    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Grades saved successfully!')),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error saving grades.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], 
      appBar: AppBar(
        title: const Text('Grade Entry'),
        backgroundColor: kGradeAccentColor, 
        foregroundColor: Colors.white, 
        elevation: 4,
        // The leading widget is usually provided by the navigation framework (the back arrow)
      ),
      body: Consumer<TeacherProvider>(
        builder: (context, teacherProvider, child) {
          
          if (teacherProvider.isLoading && teacherProvider.currentGradeEntries.isEmpty) {
             return const Center(child: CircularProgressIndicator());
          }
          
          if (teacherProvider.assignedClasses.isEmpty || teacherProvider.assignedSubjects.isEmpty) {
             return const Center(child: Padding(
               padding: EdgeInsets.all(32.0),
               child: Text('You are not assigned to any classes or subjects yet.', textAlign: TextAlign.center),
             ));
          }

          return Form(
            key: _formKey,
            child: Column(
              children: [
                // Header/Settings Area wrapped in a Card
                Card(
                  margin: const EdgeInsets.all(16.0),
                  elevation: 5,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Grade Settings',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold, 
                            color: kTeacherPrimaryColor
                          ),
                        ),
                        const Divider(color: Colors.grey),

                        // --- Class Selector ---
                        DropdownButtonFormField<ClassModel>(
                          decoration: InputDecoration(
                            labelText: 'Select Class', 
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.class_),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: kTeacherPrimaryColor, width: 2)
                            ),
                          ),
                          value: _selectedClass, 
                          items: teacherProvider.assignedClasses.map((ClassModel classModel) {
                            return DropdownMenuItem<ClassModel>(
                              value: classModel,
                              child: Text(classModel.name),
                            );
                          }).toList(),
                          onChanged: (ClassModel? newClass) {
                            if (newClass != null) {
                              setState(() {
                                _selectedClass = newClass;
                                if (_selectedSubject != null) {
                                    // Fetch grades for the new class/subject combination
                                    _fetchGrades(newClass.id, _selectedSubject!.id);
                                } else {
                                    // Only fetch students if subject is not yet selected (id: -1 is a placeholder)
                                    _fetchGrades(newClass.id, -1);
                                }
                              });
                            }
                          },
                          validator: (value) => value == null ? 'Select a class' : null,
                        ),
                        const SizedBox(height: 10),

                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<SubjectModel>(
                                decoration: InputDecoration(
                                  labelText: 'Subject', 
                                  border: const OutlineInputBorder(),
                                  prefixIcon: const Icon(Icons.book),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: kTeacherPrimaryColor, width: 2)
                                  ),
                                ),
                                value: _selectedSubject, 
                                items: teacherProvider.assignedSubjects.map((SubjectModel subject) {
                                  return DropdownMenuItem<SubjectModel>(
                                    value: subject,
                                    child: Text(subject.name),
                                  );
                                }).toList(),
                                onChanged: (SubjectModel? newSubject) {
                                  setState(() {
                                    _selectedSubject = newSubject;
                                    if (_selectedClass != null && newSubject != null) {
                                      // Fetch grades for the class/new subject combination
                                      _fetchGrades(_selectedClass!.id, newSubject.id);
                                    }
                                  });
                                },
                                validator: (value) => value == null ? 'Select a subject' : null,
                              ),
                            ),
                            const SizedBox(width: 10),

                            SizedBox(
                              width: 100,
                              child: TextFormField(
                                initialValue: _maxScore.toString(),
                                keyboardType: TextInputType.number,
                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                decoration: InputDecoration(
                                  labelText: 'Max Score',
                                  border: const OutlineInputBorder(),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: kTeacherPrimaryColor, width: 2)
                                  ),
                                ),
                                onChanged: (value) {
                                  setState(() {
                                    _maxScore = int.tryParse(value) ?? 100;
                                  });
                                },
                                validator: (value) {
                                  if (value == null || value.isEmpty || int.tryParse(value)! <= 0) {
                                    return 'Must be > 0';
                                  }
                                  return null;
                                },
                                // Keep onSaved for good practice
                                onSaved: (value) {
                                  _maxScore = int.tryParse(value!) ?? 100;
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Header for Student List
                Padding(
                  padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 8.0, bottom: 8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Student Name',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold, 
                            color: kTeacherPrimaryColor
                          ),
                        ),
                      ),
                      const SizedBox(
                        width: 80,
                        child: Text(
                          'Score',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.bold, color: kTeacherPrimaryColor),
                        ),
                      ),
                    ],
                  ),
                ),

                // Student List
                teacherProvider.currentGradeEntries.isEmpty 
                    ? Expanded(
                        child: Center(
                          child: Text(
                            _selectedClass == null 
                                ? 'Select a class to load students.'
                                : 'No students found in ${_selectedClass!.name}.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : Expanded(
                        child: ListView.builder(
                          itemCount: teacherProvider.currentGradeEntries.length,
                          itemBuilder: (context, index) {
                            final entry = teacherProvider.currentGradeEntries[index];
                            return GradeEntryTile(
                              entry: entry,
                              maxScore: _maxScore,
                              onSave: (score) {
                                // This is called from onChanged in the tile
                                teacherProvider.setStudentScore(entry.student.id!, score);
                              },
                            );
                          },
                        ),
                      ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveGrades,
        label: const Text('Save Grades'),
        icon: const Icon(Icons.check),
        backgroundColor: kGradeAccentColor,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

// Reusable widget for each student's grade entry row
class GradeEntryTile extends StatelessWidget {
  final StudentGradeEntry entry;
  final int maxScore;
  // Function now handles both immediate update (onChanged) and final state (onSaved)
  final Function(int?) onSave; 

  const GradeEntryTile({
    super.key,
    required this.entry,
    required this.maxScore,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: kTeacherPrimaryColor,
          foregroundColor: Colors.white,
          child: Text(entry.student.name[0]),
        ),
        title: Text(entry.student.name),
        trailing: SizedBox(
          width: 80,
          child: TextFormField(
            // Use key here to ensure the field rebuilds correctly when the score changes
            key: ValueKey('grade_${entry.student.id}_${entry.score}'), 
            initialValue: entry.score?.toString() ?? '', 
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, color: kGradeAccentColor),
            decoration: InputDecoration(
              hintText: ' / $maxScore',
              border: const OutlineInputBorder(),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: kGradeAccentColor, width: 2)
              ),
            ),
            
            // ⭐ CRITICAL FIX: Update the Provider state immediately when the value changes
            onChanged: (value) {
              int? score = int.tryParse(value);
              // Only call onSave if the input is a valid integer or empty (for clearing the field)
              if (value.isEmpty || score != null) {
                onSave(score);
              }
              // NOTE: Validation messages will still only appear on save/validate call.
            },
            
            // Keep onSaved for completeness, though onChanged handles the state update now.
            onSaved: (value) {
              // This is here mainly to ensure the final state of the TextFormField is captured.
              onSave(int.tryParse(value ?? '')); 
            },
            
            // Validation logic remains the same
            validator: (value) {
              final score = int.tryParse(value ?? '');
              // Allow empty field (which saves score as null in the provider)
              if (value != null && value.isNotEmpty) {
                  if (score == null) {
                      return 'Invalid #.';
                  } else if (score > maxScore || score < 0) {
                      return 'Max $maxScore.';
                  }
              }
              return null;
            },
          ),
        ),
      ),
    );
  }
}