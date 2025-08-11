// lib/exam_schedule_page.dart
import 'package:flutter/material.dart';

class ExamSchedulePage extends StatelessWidget {
  final List<Map<String, dynamic>> selectedSubjects;

  const ExamSchedulePage({
    Key? key,
    required this.selectedSubjects,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Filter out subjects that do not have exam dates or have 'ไม่มีข้อมูล'
    final List<Map<String, dynamic>> subjectsWithExams = selectedSubjects
        .where((sub) =>
    sub['exam_date'] != null && sub['exam_date'] != 'ไม่มีข้อมูล' && sub['exam_date'] != 'คณะจดสอบเอง')
        .toList();

    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ตารางสอบ', style: TextStyle(color: Colors.white)),
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.blue[900],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: subjectsWithExams.isEmpty
          ? Center(
        child: Text(
          'ยังไม่มีข้อมูลตารางสอบที่เลือกไว้',
          style: TextStyle(fontSize: 18, color: isDarkMode ? Colors.white54 : Colors.grey),
          textAlign: TextAlign.center,
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: subjectsWithExams.length,
        itemBuilder: (context, index) {
          final subject = subjectsWithExams[index];
          return Card(
            elevation: 4,
            margin: const EdgeInsets.only(bottom: 16),
            color: theme.cardColor,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${index + 1}. ${subject['code']} - ${subject['title']}', // เพิ่มลำดับเลขตรงนี้
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.blueAccent : Colors.blue[900], // แก้ไขสีให้ถูกต้องตามโหมด
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'วันสอบ: ${subject['exam_date']}',
                    style: TextStyle(
                      fontSize: 16,
                      color: isDarkMode ? Colors.white : Colors.black, // แก้ไขสีให้ถูกต้องตามโหมด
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