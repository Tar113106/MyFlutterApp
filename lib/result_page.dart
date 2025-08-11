import 'package:flutter/material.dart';

class ResultPage extends StatelessWidget {
  final Map<String, dynamic> subjectData;
  final List<Map<String, dynamic>> allFoundSubjects;
  final Function(Map<String, dynamic>) onAddSubject;

  const ResultPage({
    Key? key,
    required this.subjectData,
    required this.onAddSubject,
    this.allFoundSubjects = const [],
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final appBarColor = isDarkMode ? Colors.grey[900] : Colors.blue[900];

    return Scaffold(
      appBar: AppBar(
        title: const Text('ผลการค้นหา'),
        backgroundColor: appBarColor,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (allFoundSubjects.isNotEmpty)
              ...allFoundSubjects.map((subject) => _buildSubjectCard(context, subject)).toList()
            else
              _buildSubjectCard(context, subjectData),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectCard(BuildContext context, Map<String, dynamic> subject) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDarkMode ? Colors.grey[850] : Colors.white;
    final titleColor = isDarkMode ? Colors.blueAccent : Colors.blue[900];

    // แก้ไข: ใช้ ?? เพื่อจัดการค่า null
    final infoIconColor = isDarkMode ? Colors.blue[300]! : Colors.blue[700]!;
    final infoLabelColor = isDarkMode ? Colors.white70 : Colors.grey[700]!;
    final infoValueColor = isDarkMode ? Colors.white : Colors.black87;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Card(
        color: cardColor,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${subject['code'] ?? 'N/A'} - ${subject['title'] ?? 'ไม่มีชื่อวิชา'}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: titleColor,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.add_circle, color: Colors.green[700]),
                    onPressed: () {
                      onAddSubject(subject);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildInfoRow(
                icon: Icons.person,
                label: 'อาจารย์ผู้สอน',
                value: subject['instructor'] ?? 'ไม่มีข้อมูล',
                isDarkMode: isDarkMode,
                infoIconColor: infoIconColor,
                infoLabelColor: infoLabelColor,
                infoValueColor: infoValueColor,
              ),
              _buildInfoRow(
                icon: Icons.schedule,
                label: 'วันเวลาเรียน',
                value: subject['schedule'] ?? 'ไม่มีข้อมูล',
                isDarkMode: isDarkMode,
                infoIconColor: infoIconColor,
                infoLabelColor: infoLabelColor,
                infoValueColor: infoValueColor,
              ),
              _buildInfoRow(
                icon: Icons.location_on,
                label: 'อาคาร / ห้องเรียน',
                value: '${subject['building'] ?? 'N/A'} / ${subject['room'] ?? 'N/A'}',
                isDarkMode: isDarkMode,
                infoIconColor: infoIconColor,
                infoLabelColor: infoLabelColor,
                infoValueColor: infoValueColor,
              ),
              _buildInfoRow(
                icon: Icons.calendar_today,
                label: 'วันเวลาสอบ',
                value: subject['exam_date'] ?? 'ไม่มีข้อมูล',
                isDarkMode: isDarkMode,
                infoIconColor: infoIconColor,
                infoLabelColor: infoLabelColor,
                infoValueColor: infoValueColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required dynamic value,
    required bool isDarkMode,
    required Color infoIconColor,
    required Color infoLabelColor,
    required Color infoValueColor,
  }) {
    String displayValue;
    if (value is List) {
      displayValue = value
          .map((item) =>
      'Section ${item['section']}: ${item['class_schedule'] ?? ''} ห้อง ${item['room'] ?? ''}')
          .join('\n');
    } else {
      displayValue = value?.toString() ?? 'ไม่มีข้อมูล';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: infoIconColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: infoLabelColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  displayValue,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: infoValueColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}