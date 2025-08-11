import 'package:flutter/material.dart';

class SubjectListPage extends StatefulWidget {
  final List<Map<String, dynamic>> allSubjects;
  final List<Map<String, dynamic>> selectedSubjects;
  final Function(Map<String, dynamic>) onAddSubject;

  const SubjectListPage({
    Key? key,
    required this.allSubjects,
    required this.selectedSubjects,
    required this.onAddSubject,
  }) : super(key: key);

  @override
  _SubjectListPageState createState() => _SubjectListPageState();
}

class _SubjectListPageState extends State<SubjectListPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredSubjects = [];

  @override
  void initState() {
    super.initState();
    _filteredSubjects = widget.allSubjects;
    _searchController.addListener(_filterSubjects);
  }

  void _filterSubjects() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredSubjects = widget.allSubjects
          .where((subject) =>
      (subject['code'] as String).toLowerCase().contains(query) ||
          (subject['title'] as String).toLowerCase().contains(query) ||
          (subject['instructor'] as String).toLowerCase().contains(query))
          .toList();
    });
  }

  bool _isSubjectSelected(Map<String, dynamic> subject) {
    return widget.selectedSubjects.any((selected) => selected['code'] == subject['code']);
  }

  // ฟังก์ชันใหม่สำหรับจัดการและแสดงผลข้อมูล schedule
  Widget _buildScheduleText(dynamic schedule) {
    if (schedule is List) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: schedule.map((item) {
          return Text(
            'Sec ${item['section']}: ${item['class_schedule'] ?? ''}',
            style: const TextStyle(fontSize: 14),
          );
        }).toList(),
      );
    }
    return Text(
      schedule?.toString() ?? 'ไม่มีข้อมูล',
      style: const TextStyle(fontSize: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('เลือกวิชาเรียน', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue[900],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60.0),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'ค้นหารหัสวิชา, ชื่อวิชา หรืออาจารย์',
                fillColor: Colors.white,
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
        ),
      ),
      body: _filteredSubjects.isEmpty
          ? const Center(child: Text('ไม่พบวิชาที่ค้นหา'))
          : ListView.builder(
        itemCount: _filteredSubjects.length,
        itemBuilder: (context, index) {
          final subject = _filteredSubjects[index];
          final isSelected = _isSubjectSelected(subject);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Card(
              elevation: 2,
              child: ListTile(
                title: Text(
                  '${subject['code'] ?? 'N/A'} - ${subject['title'] ?? 'ไม่มีชื่อวิชา'}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('อาจารย์: ${subject['instructor'] ?? 'ไม่มีข้อมูล'}'),
                    const SizedBox(height: 4),
                    const Text('วันเวลาเรียน:'),
                    _buildScheduleText(subject['schedule']),
                  ],
                ),
                trailing: IconButton(
                  icon: Icon(
                    isSelected ? Icons.check_circle : Icons.add_circle_outline,
                    color: isSelected ? Colors.green : Colors.blue,
                  ),
                  onPressed: isSelected
                      ? null
                      : () {
                    widget.onAddSubject(subject);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('เพิ่มวิชา ${subject['code']} แล้ว'),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterSubjects);
    _searchController.dispose();
    super.dispose();
  }
}