// lib/selected_subjects_page.dart
import 'package:flutter/material.dart';

class SelectedSubjectsPage extends StatefulWidget {
  final List<Map<String, dynamic>> selectedSubjects;
  final Function(Map<String, dynamic>) onRemoveSubject;
  final Function() onScheduleUpdated; // เพิ่มพารามิเตอร์นี้

  const SelectedSubjectsPage({
    Key? key,
    required this.selectedSubjects,
    required this.onRemoveSubject,
    required this.onScheduleUpdated, // เพิ่มใน constructor
  }) : super(key: key);

  @override
  _SelectedSubjectsPageState createState() => _SelectedSubjectsPageState();
}

class _SelectedSubjectsPageState extends State<SelectedSubjectsPage> {
  late List<Map<String, dynamic>> _localSelectedSubjects;
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  int _totalCredits = 0;

  @override
  void initState() {
    super.initState();
    _localSelectedSubjects = List.from(widget.selectedSubjects);
    _calculateTotalCredits();
  }

  void _calculateTotalCredits() {
    int total = 0;
    for (var subject in _localSelectedSubjects) {
      if (subject['credit'] is int) {
        total += subject['credit'] as int;
      }
    }
    _totalCredits = total;
  }

  void _handleRemove(int index) {
    final removedSubject = _localSelectedSubjects[index];

    _listKey.currentState?.removeItem(
      index,
          (context, animation) => _buildRemovedItem(removedSubject, animation),
      duration: const Duration(milliseconds: 300),
    );

    widget.onRemoveSubject(removedSubject);

    setState(() {
      _localSelectedSubjects.removeAt(index);
      _calculateTotalCredits(); // อัปเดตหน่วยกิตหลังจากลบวิชา
    });

    widget.onScheduleUpdated(); // เรียกใช้ฟังก์ชันเมื่อมีการอัปเดตตาราง

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('ลบวิชา ${removedSubject['code']} แล้ว'),
      ),
    );
  }

  Widget _buildRemovedItem(Map<String, dynamic> subject, Animation<double> animation) {
    return SizeTransition(
      sizeFactor: animation,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          child: ListTile(
            title: Text(
              '${subject['code']} - ${subject['title']}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('หน่วยกิต: ${subject['credit']}'),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('วิชาที่เลือก'),
        backgroundColor: Colors.blue[900],
      ),
      body: _localSelectedSubjects.isEmpty
          ? const Center(
        child: Text(
          'ยังไม่มีวิชาที่เลือกไว้',
          style: TextStyle(fontSize: 18),
        ),
      )
          : Column(
        children: [
          Expanded(
            child: AnimatedList(
              key: _listKey,
              initialItemCount: _localSelectedSubjects.length,
              itemBuilder: (context, index, animation) {
                final subject = _localSelectedSubjects[index];
                return SizeTransition(
                  sizeFactor: animation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Card(
                      elevation: 4,
                      child: ListTile(
                        title: Text(
                          '${subject['code']} - ${subject['title']}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('หน่วยกิต: ${subject['credit']}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _handleRemove(index),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'รวมหน่วยกิต: $_totalCredits',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue[900],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // TODO: Implement schedule saving logic
                },
                child: const Text('บันทึกตารางเรียน'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}