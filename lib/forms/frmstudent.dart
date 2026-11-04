import 'package:flutter/material.dart';

import '../call/student_service.dart';

class FrmStudent extends StatefulWidget {
  const FrmStudent({super.key, this.student});

  final Map<String, dynamic>? student;

  @override
  State<FrmStudent> createState() => _FrmStudentState();
}

class _FrmStudentState extends State<FrmStudent> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController fullNameController = TextEditingController();

  final TextEditingController emailController = TextEditingController();

  List<Map<String, dynamic>> departments = [];
  String? selectedDepartmentId;
  String? departmentLoadError;
  bool isLoadingDepartments = true;
  bool isSaving = false;

  List<Map<String, dynamic>> supervisor = [];
  String? selectedSupervisorId;
  String? supervisorLoadError;
  bool isLoadingSupervisors = true;
  bool isSavingSupervisor = false;

  @override
  void initState() {
    super.initState();

    final existing = widget.student;
    if (existing != null) {
      fullNameController.text = existing['full_name']?.toString() ?? '';
      emailController.text = existing['email_address']?.toString() ?? '';
      selectedDepartmentId = existing['department_id']?.toString();
      selectedSupervisorId = existing['supervisor_id']?.toString();
    }

    loadDepartments();
    loadSupervisors();
  }

  Future<void> loadDepartments() async {
    try {
      final List<Map<String, dynamic>> result =
          await StudentService.getDepartments();
      if (!mounted) return;
        setState(() {
          departments = result;
          departmentLoadError = null;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        departmentLoadError = error.toString().replaceFirst('Exception: ', '');
      });
    }

    try {
      final List<Map<String, dynamic>> result =
          await StudentService.getDepartments();

      if (!mounted) {
        return;
      }

      setState(() {
        departments = result;
        selectedDepartmentId = widget.student?['department_id']?.toString();
        isLoadingDepartments = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        departmentLoadError = error.toString().replaceFirst('Exception: ', '');
        isLoadingDepartments = false;
      });
    }
  }

  Future<void> loadSupervisors() async {
    try {
      final List<Map<String, dynamic>> result =
          await StudentService.getSupervisors();
      if (!mounted) return;
        setState(() {
          supervisor = result;
          supervisorLoadError = null;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        supervisorLoadError = error.toString().replaceFirst('Exception: ', '');
      });
    }

    try {
      final List<Map<String, dynamic>> result =
          await StudentService.getSupervisors();

      if (!mounted) {
        return;
      }

      setState(() {
        supervisor = result;
        selectedSupervisorId = widget.student?['supervisor_id']?.toString();
        isLoadingSupervisors = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        supervisorLoadError = error.toString().replaceFirst('Exception: ', '');
        isLoadingSupervisors = false;
      });
    }
  }

  Future<void> saveStudent() async {
    final bool valid = formKey.currentState?.validate() ?? false;

    if (!valid) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final existing = widget.student;
      final result = existing == null
      ? await StudentService.addStudent(
        fullName: fullNameController.text,
        department: selectedDepartmentId!,
        emailAddress: emailController.text,
        supervisor: selectedSupervisorId!,
      )
      : await StudentService.updateStudent(
        studentId: existing['id']?.toString()??'',
        fullName: fullNameController.text,
        department: selectedDepartmentId!,
        emailAddress: emailController.text,
        supervisor: selectedSupervisorId!,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message']?.toString() ?? 'Student successfully added.',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.person_add, color: Colors.indigo),
          SizedBox(width: 10),
          Text('Add Student', style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: fullNameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Full name is required.';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 15),
                DropdownButtonFormField<String>(
                  key: ValueKey('department-$isLoadingDepartments-$selectedDepartmentId',),
                  initialValue: !isLoadingDepartments && departments.any((item)=> item['id']?.toString() == selectedDepartmentId,) ? selectedDepartmentId : null,
                  decoration: const InputDecoration(
                    labelText: 'Department *',
                    border: OutlineInputBorder(),
                  ),
                  isExpanded: true,
                  items: departments.map((department) {
                    return DropdownMenuItem<String>(
                      value: department['id'] as String,
                      child: Text(department['name'] as String),
                    );
                  }).toList(),
                  onChanged: isLoadingDepartments || departmentLoadError != null
                      ? null
                      : (String? value) {
                          setState(() {
                            selectedDepartmentId = value;
                          });
                        },
                  validator: (String? value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a department.';
                    }

                    return null;
                  },
                ),
                if (isLoadingDepartments)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: LinearProgressIndicator(),
                  ),
                if (departmentLoadError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            departmentLoadError!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                        TextButton(
                          onPressed: loadDepartments,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address *',
                    hintText: 'Example: student@email.com',
                    border: OutlineInputBorder(),
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email address is required.';
                    }

                    final RegExp emailPattern = RegExp(
                      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                    );

                    if (!emailPattern.hasMatch(value.trim())) {
                      return 'Enter a valid email address.';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 15),
                DropdownButtonFormField<String>(
                  key: ValueKey('supervisor-$isLoadingSupervisors-$selectedSupervisorId'),
                  initialValue: !isLoadingSupervisors && supervisor.any((item) => item['id']?.toString() == selectedSupervisorId) ? selectedSupervisorId : null,
                  decoration: const InputDecoration(
                    labelText: 'Supervisor *',
                    border: OutlineInputBorder(),
                  ),
                  isExpanded: true,
                  items: supervisor.map((supervisor) {
                    return DropdownMenuItem<String>(
                      value: supervisor['id'] as String,
                      child: Text(supervisor['name'] as String),
                    );
                  }).toList(),
                  onChanged: isLoadingSupervisors || supervisorLoadError != null
                      ? null
                      : (String? value) {
                          setState(() {
                            selectedSupervisorId = value;
                          });
                        },
                  validator: (String? value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a supervisor.';
                    }

                    return null;
                  },
                ),
                if (isLoadingSupervisors)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: LinearProgressIndicator(),
                  ),
                if (supervisorLoadError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            supervisorLoadError!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                        TextButton(
                          onPressed: loadSupervisors,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: isSaving
              ? null
              : () {
                  Navigator.pop(context, false);
                },
          child: const Text('Cancel'),
        ),
        ElevatedButton.icon(
          onPressed: isSaving ? null : saveStudent,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
          ),
          icon: isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.save),
          label: Text(isSaving ? 'Saving...' : 'Save'),
        ),
      ],
    );
  }
}
