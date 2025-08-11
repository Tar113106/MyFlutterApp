// lib/main.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:MySchedule/result_page.dart';
import 'package:MySchedule/schedule_view_page.dart';
import 'package:MySchedule/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:MySchedule/exam_schedule_page.dart';
import 'package:MySchedule/expandable_fab.dart';
import 'package:provider/provider.dart';
import 'package:MySchedule/theme_provider.dart';
import 'package:MySchedule/notification_service.dart';
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';
import 'package:MySchedule/about_page.dart'; // Import the About Page

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  NotificationService().init();
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Ram Chatbot App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          elevation: 4,
        ),
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.grey[900],
        cardColor: Colors.grey[850],
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.grey[900],
          foregroundColor: Colors.white,
          elevation: 4,
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          bodyLarge: TextStyle(color: Colors.white70),
          bodyMedium: TextStyle(color: Colors.white60),
        ),
        iconTheme: const IconThemeData(
          color: Colors.white70,
        ),
        listTileTheme: const ListTileThemeData(
          iconColor: Colors.white70,
        ),
      ),
      themeMode: themeProvider.themeMode,
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _selectedSubjects = [];
  List<Map<String, dynamic>> _activeSchedule = [];
  bool _isLoading = true;
  bool _isSearching = false;

  final NotificationService _notificationService = NotificationService();
  late List<dynamic> _allSubjects;

  @override
  void initState() {
    super.initState();
    _notificationService.init();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    await _loadSubjectsData();
    await _loadSelectedSchedule();
    await _loadActiveSchedule();
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadSubjectsData() async {
    final String jsonString = await rootBundle.loadString('assets/data.json');
    _allSubjects = json.decode(jsonString);
  }

  Future<void> _loadSelectedSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    final scheduleString = prefs.getString('selected_subjects');
    if (scheduleString != null) {
      final List<dynamic> loadedList = json.decode(scheduleString);
      if (mounted) {
        setState(() {
          _selectedSubjects = loadedList.cast<Map<String, dynamic>>();
        });
      }
    }
  }

  Future<void> _saveSelectedSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    final scheduleString = json.encode(_selectedSubjects);
    await prefs.setString('selected_subjects', scheduleString);
  }

  Future<void> _loadActiveSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    final scheduleString = prefs.getString('active_schedule');
    if (scheduleString != null) {
      final List<dynamic> loadedList = json.decode(scheduleString);
      if (mounted) {
        setState(() {
          _activeSchedule = loadedList.cast<Map<String, dynamic>>();
        });
      }
    }
  }

  Future<void> _saveActiveSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    final scheduleString = json.encode(_activeSchedule);
    await prefs.setString('active_schedule', scheduleString);
  }

  void _removeSubjectFromSchedule(Map<String, dynamic> subject) {
    setState(() {
      _activeSchedule.removeWhere((sub) => sub['code'] == subject['code']);
    });
    _saveActiveSchedule();
    _showSnackBar('ลบวิชา ${subject['code']} แล้ว');
  }

  bool _checkConflict(Map<String, dynamic> newSubject) {
    dynamic newScheduleData = newSubject['schedule'];
    dynamic newExamDateData = newSubject['exam_date'];

    String newSchedule = '';
    if (newScheduleData is List) {
      newSchedule = newScheduleData.map((item) => item['class_schedule']?.toString() ?? '').join(', ');
    } else {
      newSchedule = newScheduleData?.toString() ?? '';
    }

    String newExamDate = newExamDateData?.toString() ?? '';

    for (var existingSubject in _selectedSubjects) {
      dynamic existingScheduleData = existingSubject['schedule'];
      dynamic existingExamDateData = existingSubject['exam_date'];

      String existingSchedule = '';
      if (existingScheduleData is List) {
        existingSchedule = existingScheduleData.map((item) => item['class_schedule']?.toString() ?? '').join(', ');
      } else {
        existingSchedule = existingScheduleData?.toString() ?? '';
      }

      String existingExamDate = existingExamDateData?.toString() ?? '';

      if (newSchedule.isNotEmpty && existingSchedule.isNotEmpty) {
        if (newSchedule == existingSchedule && newSubject['code']?.toString() != existingSubject['code']?.toString()) {
          return true;
        }
      }

      if (newExamDate.isNotEmpty && existingExamDate.isNotEmpty) {
        if (newExamDate == existingExamDate) {
          return true;
        }
      }
    }
    return false;
  }

  Future<void> _addSubject(Map<String, dynamic> newSubject) async {
    if (_selectedSubjects.length >= 7) {
      _showAlertDialog('ไม่สามารถเพิ่มวิชาได้', 'คุณได้เลือกครบ 7 วิชาแล้วตามข้อกำหนดของมหาวิทยาลัย');
      return;
    }

    if (_selectedSubjects.any((sub) => sub['code']?.toString() == newSubject['code']?.toString())) {
      _showAlertDialog('ข้อผิดพลาด', 'วิชานี้ถูกเพิ่มแล้ว');
      return;
    }

    if (_checkConflict(newSubject)) {
      bool confirmAdd = await _showConfirmationDialog(
          'คำเตือน: วิชาชนกัน',
          'วันเวลาเรียนหรือวันเวลาสอบของวิชา ${newSubject['code']} ชนกับวิชาที่คุณเลือกไว้แล้ว\n\nคุณยังต้องการเพิ่มวิชานี้หรือไม่?'
      );

      if (!confirmAdd) {
        return;
      }
    }

    if (mounted) {
      setState(() {
        _selectedSubjects.add(newSubject);
      });
    }

    await _saveSelectedSchedule(); // บันทึกข้อมูลลง SharedPreferences
    _showSnackBar('เพิ่มวิชา ${newSubject['code']} แล้ว');
  }

  void _searchSubject() async {
    final String searchText = _searchController.text.toUpperCase().trim();
    if (searchText.isEmpty) {
      _showAlertDialog('ข้อผิดพลาด', 'กรุณาป้อนรหัสวิชา');
      return;
    }

    setState(() {
      _isSearching = true;
    });

    final List<Map<String, dynamic>> foundSubjects = await compute(
      _performSearch,
      {
        'subjects': _allSubjects,
        'searchText': searchText,
      },
    );

    if (mounted) {
      setState(() {
        _isSearching = false;
      });

      if (foundSubjects.isNotEmpty) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResultPage(
              subjectData: foundSubjects.first,
              allFoundSubjects: foundSubjects,
              onAddSubject: _addSubject,
            ),
          ),
        );
      } else {
        _showAlertDialog('ไม่พบรหัสวิชาดังกล่าว', 'ไม่พบรหัสวิชา: $searchText');
      }
    }
  }

  static List<Map<String, dynamic>> _performSearch(Map<String, dynamic> data) {
    final List<dynamic> allSubjects = data['subjects'];
    final String searchText = data['searchText'];

    return allSubjects
        .where((subject) =>
    subject['code'] != null &&
        subject['code']
            .toString()
            .toUpperCase()
            .startsWith(searchText))
        .toList()
        .cast<Map<String, dynamic>>();
  }

  void _showAlertDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: const Text('ตกลง'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<bool> _showConfirmationDialog(String title, String message) async {
    return await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: const Text('ยกเลิก'),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            TextButton(
              child: const Text('เพิ่มวิชา'),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    ) ?? false;
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _removeSubject(Map<String, dynamic> subject) {
    setState(() {
      _selectedSubjects.removeWhere((sub) => sub['code']?.toString() == subject['code']?.toString());
    });
    _saveSelectedSchedule();
  }

  Future<void> _updateActiveSchedule(List<Map<String, dynamic>> newSchedule) async {
    setState(() {
      _activeSchedule = newSchedule;
      _selectedSubjects = [];
    });
    await _saveActiveSchedule();
    await _saveSelectedSchedule();
    if (mounted) {
      Navigator.of(context).pop();
    }

    await _notificationService.cancelAllNotifications();

    int notificationId = 0;
    for (var subject in newSchedule) {
      final scheduleData = subject['schedule'];
      if (scheduleData is List) {
        for (var section in scheduleData) {
          final scheduleString = section['class_schedule']?.toString() ?? '';
          if (scheduleString.isNotEmpty) {
            final parts = scheduleString.split(' ');
            if (parts.length >= 2) {
              final dayOfWeek = parts.first;
              final timeString = parts[1];
              final timeParts = timeString.split('-');
              if (timeParts.length >= 1) {
                final startTimeString = timeParts[0];
                final hour = int.tryParse(startTimeString.substring(0, 2));
                final minute = int.tryParse(startTimeString.substring(2));
                if (hour != null && minute != null) {
                  await _notificationService.scheduleDailyClassNotification(
                    id: notificationId++,
                    title: 'เตือนเข้าเรียน',
                    body: 'วิชา ${subject['code']?.toString() ?? ''} (${subject['title']?.toString() ?? ''}) เวลา ${timeString} ที่ห้อง ${section['room']?.toString() ?? ''}',
                    time: TimeOfDay(hour: hour, minute: minute),
                    dayOfWeek: dayOfWeek,
                  );
                }
              }
            }
          }
        }
      } else {
        final scheduleString = scheduleData?.toString() ?? '';
        if (scheduleString.isNotEmpty) {
          final parts = scheduleString.split(' ');
          if (parts.length >= 2) {
            final dayOfWeek = parts.first;
            final timeString = parts[1];
            final timeParts = timeString.split('-');
            if (timeParts.length >= 1) {
              final startTimeString = timeParts[0];
              final hour = int.tryParse(startTimeString.substring(0, 2));
              final minute = int.tryParse(startTimeString.substring(2));
              if (hour != null && minute != null) {
                await _notificationService.scheduleDailyClassNotification(
                  id: notificationId++,
                  title: 'เตือนเข้าเรียน',
                  body: 'วิชา ${subject['code']?.toString() ?? ''} (${subject['title']?.toString() ?? ''}) เวลา ${timeString} ที่ห้อง ${subject['room']?.toString() ?? ''}',
                  time: TimeOfDay(hour: hour, minute: minute),
                  dayOfWeek: dayOfWeek,
                );
              }
            }
          }
        }
      }

      final examDateString = subject['exam_date']?.toString() ?? '';
      if (examDateString.isNotEmpty && examDateString != 'ไม่มีข้อมูล') {
        try {
          final examDate = DateFormat('dd MMM yyyy').parse(examDateString.replaceAll(' ', '-'));
          await _notificationService.scheduleExamNotification(
            id: notificationId++,
            title: 'เตือนสอบ',
            body: 'วิชา ${subject['code']?.toString() ?? ''} (${subject['title']?.toString() ?? ''}) สอบวันที่ ${examDateString}',
            examDate: examDate,
          );
        } catch (e) {
          if (kDebugMode) {
            print('Error parsing exam date: $e');
          }
        }
      }
    }
  }

  Future<void> _deleteActiveSchedule() async {
    setState(() {
      _activeSchedule = [];
    });
    await _saveActiveSchedule();
    await _notificationService.cancelAllNotifications();
    _showSnackBar('ลบตารางเรียนที่บันทึกไว้แล้ว');
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final logoPath = isDarkMode ? 'assets/ru_logo_dark.png' : 'assets/ru_logo.png';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: RichText(
          text: TextSpan(
            style: const TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            children: <TextSpan>[
              const TextSpan(text: 'ค้นหา '),
              TextSpan(
                text: 'รายวิชา',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.yellow[300],
                  fontSize: 22,
                ),
              ),
            ],
          ),
        ),
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[850]
            : Colors.blue[900],
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              isDarkMode ? Icons.wb_sunny : Icons.nightlight_round,
              color: Colors.white,
            ),
            onPressed: () {
              themeProvider.toggleTheme(!isDarkMode);
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[850]
                    : Colors.blue[900],
              ),
              child: const Text(
                'เมนู',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('เกี่ยวกับ'),
              onTap: () {
                Navigator.pop(context); // ปิด drawer
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AboutPage()),
                );
              },
            ),
          ],
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: _isSearching
              ? const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('กำลังค้นหาข้อมูล...', style: TextStyle(fontSize: 16)),
            ],
          )
              : Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                logoPath,
                height: 200,
              ),
              const SizedBox(height: 32),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.0),
                ),
                color: Theme.of(context).cardColor,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'ป้อนรหัสวิชา เช่น ACC1101',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.search),
                            onPressed: _searchSubject,
                          ),
                        ),
                        onSubmitted: (_) => _searchSubject(),
                      ),
                      const SizedBox(height: 16.0),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _searchSubject,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[900],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16.0),
                          ),
                          child: const Text(
                            'ค้นหา',
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                        ),
                      ),
                      if (_activeSchedule.isNotEmpty) ...[
                        const SizedBox(height: 16.0),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ScheduleViewPage(
                                    schedule: _activeSchedule,
                                    onDeleteSubject: _removeSubjectFromSchedule,
                                    onScheduleUpdated: () {
                                      setState(() {});
                                    },
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange[700],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16.0),
                            ),
                            child: const Text(
                              'ดูตารางเรียนที่บันทึกไว้',
                              style: TextStyle(fontSize: 18, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _selectedSubjects.isNotEmpty
          ? ExpandableFab(
        children: [
          FloatingActionButton(
            heroTag: 'examFab',
            backgroundColor: Colors.red[700],
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ExamSchedulePage(
                    selectedSubjects: _selectedSubjects,
                  ),
                ),
              );
            },
            child: const Icon(Icons.calendar_today, color: Colors.white),
          ),
          FloatingActionButton(
            heroTag: 'listFab',
            backgroundColor: Colors.green[700],
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ScheduleViewPage(
                    schedule: _selectedSubjects,
                    onDeleteSubject: _removeSubject,
                    onScheduleUpdated: () {
                      _saveSelectedSchedule();
                      setState(() {});
                    },
                  ),
                ),
              );
            },
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.list, color: Colors.white),
                Positioned(
                  left: -20,
                  top: -20,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 20,
                      minHeight: 20,
                    ),
                    child: Text(
                      '${_selectedSubjects.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}