// lib/schedule_generator_page.dart
import 'package:flutter/material.dart';

class ScheduleGeneratorPage extends StatefulWidget {
  final List<Map<String, dynamic>> allSubjects;  final Function(List<Map<String, dynamic>>) onScheduleSelected;

  const ScheduleGeneratorPage({
    Key? key,
    required this.allSubjects,
    required this.onScheduleSelected,
  }) : super(key: key);

  @override
  _ScheduleGeneratorPageState createState() => _ScheduleGeneratorPageState();
}

class _ScheduleGeneratorPageState extends State<ScheduleGeneratorPage> {
  List<Map<String, dynamic>> _selectedSubjectsToGenerate = [];
  List<List<Map<String, dynamic>>> _possibleSchedules = [];

  // TODO: สร้างฟังก์ชันสำหรับตรวจจับการชนกัน
  bool _checkConflict(List<Map<String, dynamic>> schedule) {
    // โค้ดสำหรับตรวจสอบการชนกัน
    // ...
    return false;
  }

  // TODO: สร้างฟังก์ชันสำหรับสร้างตารางเรียนที่เป็นไปได้ทั้งหมด
  void _generateSchedules() {
    // โค้ดสำหรับสร้างตารางเรียน
    // ...
    setState(() {
      // อัปเดต _possibleSchedules
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('สร้างตารางเรียนอัตโนมัติ'),
        backgroundColor: Colors.blue[900],
      ),
      body: Column(
        children: [
          // ส่วนสำหรับเลือกวิชาที่ต้องการให้จัดตาราง
          Expanded(
            child: ListView.builder(
              itemCount: widget.allSubjects.length,
              itemBuilder: (context, index) {
                final subject = widget.allSubjects[index];
                return CheckboxListTile(
                  title: Text('${subject['code']} - ${subject['title']}'),
                  value: _selectedSubjectsToGenerate.contains(subject),
                  onChanged: (bool? value) {
                    setState(() {
                      if (value == true) {
                        _selectedSubjectsToGenerate.add(subject);
                      } else {
                        _selectedSubjectsToGenerate.remove(subject);
                      }
                    });
                  },
                );
              },
            ),
          ),
          ElevatedButton(
            onPressed: _generateSchedules,
            child: const Text('จัดตารางเรียน'),
          ),
          // ส่วนสำหรับแสดงผลลัพธ์
          Expanded(
            child: ListView.builder(
              itemCount: _possibleSchedules.length,
              itemBuilder: (context, index) {
                final schedule = _possibleSchedules[index];
                return ListTile(
                  title: Text('ตารางเรียนที่เป็นไปได้ #${index + 1}'),
                  subtitle: Text(schedule.map((s) => s['code']).join(', ')),
                  onTap: () {
                    widget.onScheduleSelected(schedule);
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}