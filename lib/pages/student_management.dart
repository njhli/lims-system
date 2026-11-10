import 'package:flutter/material.dart';

import '../call/student_service.dart';
import '../forms/frmstudent.dart';

class StudentManagementPage extends StatefulWidget {
  const StudentManagementPage({super.key});

  @override
  State<StudentManagementPage> createState() =>
      _StudentManagementPageState();
}

class _StudentManagementPageState
    extends State<StudentManagementPage> {
  List<Map<String, dynamic>> students = [];

  bool isLoading = true;
  String errorMessage = '';
  String search = '';

  @override
  void initState() {
    super.initState();
    loadStudents();
  }

  Future<void> loadStudents() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final List<Map<String, dynamic>> result =
          await StudentService.getStudents();

      if (!mounted) {
        return;
      }

      setState(() {
        students = result;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
        errorMessage = error
            .toString()
            .replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> openStudentForm() async {
    final bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const FrmStudent();
      },
    );

    if (result == true) {
      await loadStudents();
    }
  }

  Future<void> editStudentForm(Map<String, dynamic> student) async {
    final bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return FrmStudent(student: student);
      },
    );

    if (result == true) {
      await loadStudents();
    }
  }

  Future<void> deleteStudent(Map<String, dynamic> student) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Student?'),
        content: Text('Delete information for ${valueOf(student, 'full_name')}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('cancel'),
          ),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('delete'),),
        ],
      ),
    );
    if (confirmed !=true) return;
    try {
      await StudentService.deleteStudent(studentId: student['id']?.toString()??'',);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student deleted.')),
      );

      await loadStudents();
    } catch (error){
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Unable to delete student: '
          '${error.toString().replaceFirst('Exception: ', '')}',
        ),
      ),
    );
  }}

  String valueOf(
    Map<String, dynamic> student,
    String key,
  ) {
    final String value =
        student[key]?.toString().trim() ?? '';

    return value.isEmpty ? '-' : value;
  }

  Widget buildContent() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
        if (searchstudent.isEmpty) {
    return const Center(
    child: Text('No matching found.'),
   );
    }
    

    if (errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 70,
              color: Colors.red,
            ),
            const SizedBox(height: 10),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: loadStudents,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (students.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.people_outline,
              size: 80,
              color: Colors.grey,
            ),
            const SizedBox(height: 15),
            const Text(
              'No Student Added Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Click 'Add Student' to register a student.",
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: openStudentForm,
              icon: const Icon(Icons.person_add),
              label: const Text('Add Student'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: DataTable(
          headingRowColor:
              MaterialStateProperty.all(
            Colors.indigo.shade50,
          ),
          border: TableBorder.all(
            color: Colors.grey.shade300,
          ),
          columns: const [
            DataColumn(label: Text('ID')),
            DataColumn(label: Text('Full Name')),
            DataColumn(label: Text('Department')),
            DataColumn(label: Text('Email Address')),
            DataColumn(label: Text('Supervisor')),
            DataColumn(label: Text('Action')),
          ],
          rows: searchstudent.map<DataRow>(
            (Map<String, dynamic> student) {
              return DataRow(
                cells: [
                  DataCell(
                    Text(valueOf(student, 'id')),
                  ),
                  DataCell(
                    Text(
                      valueOf(student, 'full_name'),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      valueOf(student, 'department_name'),
                    ),
                  ),
                  DataCell(
                    Text(
                      valueOf(
                        student,
                        'email_address',
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      '${student['supervisor_title'] ?? ''} ${valueOf(student, 'supervisor_name')}',
                    ),
                  ),
                DataCell(
                  Row(mainAxisSize: MainAxisSize.min,
                  children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Color.fromARGB(255, 157, 181, 63)),
                    tooltip: 'Edit',
                    onPressed: () => editStudentForm(student),),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    tooltip: 'Remove',
                    onPressed: () => deleteStudent(student),
                  ),
                  ],)
                  ),
                ],
              );
            },
          ).toList(),
        ),
      ),
    );
  }

    List<Map<String, dynamic>> get searchstudent{
    final String query = search.trim().toLowerCase();
    if (query.isEmpty){
      return students;
    }
    return students.where((student){
      final String studentName = student['full_name']?.toString().toLowerCase()??'';
      final String email = student['email_address']?.toString().toLowerCase()??'';

      return studentName.contains(query)||email.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade100,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'Student Information',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${students.length} student(s)',
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment:
                MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed:
                    isLoading ? null : loadStudents,
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh'),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: openStudentForm,
                icon: const Icon(Icons.person_add),
                label: const Text('Add Student'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),

          SizedBox(width: 320,child: 
              TextField(
              decoration: InputDecoration(
                hintText: 'search',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: search.isEmpty?null: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {setState((){search = '';});
                  },
                ),
              ),
              onChanged: (value) {setState(() {
                search = value;
              });},
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Card(
              child: SizedBox(
                width: double.infinity,
                child: buildContent(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}