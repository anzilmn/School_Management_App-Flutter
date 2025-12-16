import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/core/models/grade_entry_model.dart';
import 'package:school_management_app/features/student/provider/student_provider.dart';
// Assuming these colors are defined somewhere or copy-pasted here for context:
const Color kStudentDashboardPrimary = Color(0xFF4DB6AC); // Teal 400
const Color kStudentDashboardAccent = Color(0xFFE0F2F1); // Teal 50 - Light background
const Color kDashboardTextColor = Color(0xFF004D40); // Dark Teal

class GradesViewerScreen extends StatefulWidget {
  const GradesViewerScreen({super.key});

  @override
  State<GradesViewerScreen> createState() => _GradesViewerScreenState();
}

class _GradesViewerScreenState extends State<GradesViewerScreen> {
  @override
  void initState() {
    super.initState();
    // Load the student's grades when the screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<StudentProvider>(context, listen: false).fetchGrades();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- PREMIUM APP BAR ---
      appBar: AppBar(
        title: const Text('My Marks & Grades', style: TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: kStudentDashboardPrimary,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      backgroundColor: kStudentDashboardAccent, // Light background for contrast
      body: Consumer<StudentProvider>(
        builder: (context, studentProvider, child) {
          if (studentProvider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: kDashboardTextColor));
          }

          // Sort grades by date (most recent first) before displaying
          final grades = studentProvider.grades
            ..sort((a, b) => b.date.compareTo(a.date));

          if (grades.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.school, size: 70, color: kStudentDashboardPrimary.withOpacity(0.7)),
                  const SizedBox(height: 15),
                  const Text(
                    'No assessment records found.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, color: kDashboardTextColor),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: studentProvider.fetchGrades,
                    icon: const Icon(Icons.refresh, color: kDashboardTextColor),
                    label: const Text('Refresh Grades', style: TextStyle(color: kDashboardTextColor)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: kDashboardTextColor),
                    ),
                  )
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: grades.length,
            itemBuilder: (context, index) {
              final entry = grades[index];
              // Use the percentage getter from the GradeEntry model
              final percentage = entry.percentage; 
              
              return PremiumGradeTile(entry: entry, percentage: percentage);
            },
          );
        },
      ),
    );
  }
}

// Renamed and updated for premium styling
class PremiumGradeTile extends StatelessWidget {
  final GradeEntry entry;
  final double percentage;
  
  const PremiumGradeTile({
    super.key,
    required this.entry,
    required this.percentage,
  });

  // Helper method to get the descriptive letter grade (optional but helpful)
  String _getLetterGrade(double percent) {
    if (percent >= 90) return 'A+';
    if (percent >= 80) return 'A';
    if (percent >= 70) return 'B';
    if (percent >= 60) return 'C';
    if (percent >= 50) return 'D';
    return 'F';
  }

  // Helper method to determine the color
  Color _getScoreColor(double percent) {
    if (percent >= 80) return const Color(0xFF388E3C); // Dark Green
    if (percent >= 60) return const Color(0xFFFBC02D); // Dark Yellow/Amber
    return const Color(0xFFD32F2F); // Dark Red
  }

  @override
  Widget build(BuildContext context) {
    final scoreColor = _getScoreColor(percentage);
    final letterGrade = _getLetterGrade(percentage);

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 6, // Higher elevation for premium feel
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        // Optional subtle border
        side: BorderSide(color: Colors.grey.shade100, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            // 1. Leading: Grade Percentage and Letter
            Container(
              width: 80,
              height: 80,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scoreColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: scoreColor, width: 2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${percentage.toStringAsFixed(0)}%',
                    style: TextStyle(color: scoreColor, fontWeight: FontWeight.w900, fontSize: 18),
                  ),
                  Text(
                    'Grade $letterGrade',
                    style: TextStyle(color: scoreColor.withOpacity(0.8), fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 15),

            // 2. Center: Subject Name and Teacher/Source Indicator (UPDATED)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    entry.subjectName, 
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: kDashboardTextColor),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      // Icon representing a teacher or mark-entry
                      Icon(Icons.person, size: 16, color: kStudentDashboardPrimary), 
                      const SizedBox(width: 4),
                      // Text indicating the source of the grade (instead of examType)
                      const Text( 
                        'Mark Added by Teacher', // <--- FIXED TEXT
                        style: TextStyle(fontSize: 14, color: kDashboardTextColor),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // 3. Trailing: Raw Score and Date (UNCHANGED)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  // Raw Score: Mark obtained / Max possible mark
                  '${entry.score.toStringAsFixed(0)}/${entry.maxScore.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kDashboardTextColor),
                ),
                const SizedBox(height: 4),
                Text(
                  entry.date,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}