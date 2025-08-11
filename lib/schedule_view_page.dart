import 'package:flutter/material.dart';

class ScheduleViewPage extends StatefulWidget {
  final List<Map<String, dynamic>> schedule;
  final Function(Map<String, dynamic>)? onDeleteSubject;
  final Function() onScheduleUpdated;

  const ScheduleViewPage({
    Key? key,
    required this.schedule,
    this.onDeleteSubject,
    required this.onScheduleUpdated,
  }) : super(key: key);

  @override
  _ScheduleViewPageState createState() => _ScheduleViewPageState();
}

class _ScheduleViewPageState extends State<ScheduleViewPage> {
  late List<Map<String, dynamic>> _currentSchedule;

  @override
  void initState() {
    super.initState();
    _currentSchedule = List.from(widget.schedule);
  }

  void _deleteSubject(Map<String, dynamic> subject) {
    if (widget.onDeleteSubject != null) {
      widget.onDeleteSubject!(subject);
    }
    setState(() {
      _currentSchedule.removeWhere((sub) => sub['code'] == subject['code']);
    });
    widget.onScheduleUpdated();
  }

  Future<void> _confirmDelete(Map<String, dynamic> subject) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ยืนยันการลบ'),
        content: Text('คุณต้องการลบวิชา ${subject['code']} นี้หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('ยกเลิก'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('ลบ'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      _deleteSubject(subject);
    }
  }

  int _calculateTotalCredits() {
    // แก้ไข: ใช้จำนวนวิชาทั้งหมดในรายการคูณด้วย 3 หน่วยกิต
    return _currentSchedule.length * 3;
  }

  List<String> _checkConflict(Map<String, dynamic> currentSubject) {
    List<String> conflictMessages = [];

    for (var otherSubject in _currentSchedule) {
      if (currentSubject['code'] == otherSubject['code']) continue;

      final currentSchedule = (currentSubject['schedule'] is List)
          ? (currentSubject['schedule'] as List)
          .map((item) => item['class_schedule']?.toString() ?? '')
          .join(', ')
          : currentSubject['schedule']?.toString() ?? '';
      final otherSchedule = (otherSubject['schedule'] is List)
          ? (otherSubject['schedule'] as List)
          .map((item) => item['class_schedule']?.toString() ?? '')
          .join(', ')
          : otherSubject['schedule']?.toString() ?? '';

      if (currentSchedule.isNotEmpty && currentSchedule == otherSchedule) {
        conflictMessages.add('วันเวลาเรียนชนกับวิชา ${otherSubject['code']}');
      }

      final currentExamDate = currentSubject['exam_date']?.toString() ?? '';
      final otherExamDate = otherSubject['exam_date']?.toString() ?? '';
      if (currentExamDate.isNotEmpty && currentExamDate != 'คณะจัดสอบเอง' && currentExamDate == otherExamDate) {
        conflictMessages.add('วันสอบชนกับวิชา ${otherSubject['code']}');
      }
    }
    return conflictMessages;
  }

  Widget _buildSubjectCard(Map<String, dynamic> subject) {
    String schedule = '';
    final scheduleData = subject['schedule'];
    if (scheduleData is List) {
      schedule = scheduleData.map((item) => item['class_schedule']?.toString() ?? '').join(', ');
    } else {
      schedule = scheduleData?.toString() ?? '';
    }

    String room = '';
    if (scheduleData is List) {
      room = scheduleData.map((item) => item['room']?.toString() ?? '').join(', ');
    } else {
      room = subject['room']?.toString() ?? '';
    }

    String examDate = subject['exam_date']?.toString() ?? 'ไม่มีข้อมูล';

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final conflictMessages = _checkConflict(subject);
    final hasConflict = conflictMessages.isNotEmpty;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
        side: hasConflict ? const BorderSide(color: Colors.red, width: 2) : BorderSide.none,
      ),
      color: Theme.of(context).cardColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${subject['code']?.toString() ?? 'N/A'} - ${subject['title']?.toString() ?? 'N/A'}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isDarkMode ? Colors.blueAccent : Colors.blue[900],
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _confirmDelete(subject),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            if (hasConflict)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Center(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center, // จัดให้อยู่กึ่งกลาง
                    children: [
                      ...conflictMessages.map((msg) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.0),
                        child: Text(
                          msg,
                          style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                      )),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            _buildDetailRow(Icons.schedule, 'วันเวลาเรียน', schedule.isNotEmpty ? schedule : 'ไม่มีข้อมูล'),
            _buildDetailRow(Icons.location_on, 'ห้องเรียน', room.isNotEmpty ? room : 'ไม่มีข้อมูล'),
            _buildDetailRow(Icons.calendar_today, 'วันสอบ', examDate),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    final labelColor = isDarkMode ? Colors.white70 : Colors.grey[700];
    final valueColor = isDarkMode ? Colors.white : Colors.black87;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: labelColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: TextStyle(
                      fontWeight: FontWeight.normal,
                      fontSize: 14,
                      color: labelColor,
                    ),
                  ),
                  TextSpan(
                    text: value,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: valueColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('วิชาที่เลือก', style: TextStyle(color: Colors.white)),
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.blue[900],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          if (_currentSchedule.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                color: theme.cardColor,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'หน่วยกิตรวม',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white70 : Colors.black,
                        ),
                      ),
                      Text(
                        '${_calculateTotalCredits()} หน่วยกิต',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.blueAccent : Colors.blue[900],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: _currentSchedule.isEmpty
                ? Center(
              child: Text(
                'ยังไม่มีวิชาที่เลือกไว้',
                style: TextStyle(
                  fontSize: 18,
                  color: isDarkMode ? Colors.white54 : Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              itemCount: _currentSchedule.length,
              itemBuilder: (context, index) {
                final subject = _currentSchedule[index];
                return _buildSubjectCard(subject);
              },
            ),
          ),
        ],
      ),
    );
  }
}