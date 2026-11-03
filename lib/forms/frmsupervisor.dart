import 'package:flutter/material.dart';

import '../call/supervisor_service.dart';

class FrmSupervisor extends StatefulWidget {
  const FrmSupervisor({super.key, this.supervisor,});
  final Map<String, dynamic>? supervisor;

  @override
  State<FrmSupervisor> createState() => _FrmSupervisorState();
}

class _FrmSupervisorState extends State<FrmSupervisor> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController fullNameController = TextEditingController();
  final List<String> titles = const ['Dr', 'Prof', 'Ms', 'Mr'];

  List<Map<String, dynamic>> departments = [];
  String? selectedTitle;
  String? selectedDepartmentId;
  String? departmentLoadError;
  bool isLoadingDepartments = true;
  bool isSaving = false;

  List<Map<String, dynamic>> supervisors = [];
  String? selectedSupervisorId;
  String? supervisorLoadError;
  bool isLoadingSupervisors = true;
  bool isSavingS = false;

  @override
  void initState() {
    super.initState();
    loadDepartments();
    loadSupervisors();
  }

  Future<void> loadDepartments() async {
    setState(() {
      isLoadingDepartments = true;
      departmentLoadError = null;
      
    });

    try {
      final List<Map<String, dynamic>> result =
          await SupervisorService.getDepartments();

      if (!mounted) {
        return;
      }

      setState(() {
        departments = result;
        selectedDepartmentId = widget.supervisor?['department_id']?.toString();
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
    setState(() {
      isLoadingSupervisors = true;
      supervisorLoadError = '';
    });

    try {
      final Map<String, dynamic>? existing = widget.supervisor;
      if (existing != null) {
        fullNameController.text = existing['supervisor_name']?.toString() ?? '';
        final String? title = existing['title']?.toString();
        selectedTitle = titles.contains(title) ? title : null;
      }
      final List<Map<String, dynamic>> supervisorList =
          await SupervisorService.getSupervisors();

      if (!mounted) {
        return;
      }

      setState(() {
        supervisors = supervisorList;
        isLoadingSupervisors = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoadingSupervisors = false;
        supervisorLoadError = error
            .toString()
            .replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> saveSupervisor() async {
    final bool valid = formKey.currentState?.validate() ?? false;

    if (!valid) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final existing = widget.supervisor;
      final result = existing == null 
      ? await SupervisorService.addSupervisor(
        title: selectedTitle!,
        fullName: fullNameController.text,
        department: selectedDepartmentId!,
      )
      : await SupervisorService.updateSupervisor(
        id: existing['id']?.toString() ?? '',
        title: selectedTitle!,
        fullName: fullNameController.text,
        department: selectedDepartmentId!,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message']?.toString() ?? 'Supervisor successfully added.',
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.person_add, color: Colors.indigo),
          SizedBox(width: 10),
          Text('Add Supervisor', style: TextStyle(fontWeight: FontWeight.bold)),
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
                DropdownButtonFormField<String>(
                  initialValue: selectedTitle,
                  decoration: const InputDecoration(
                    labelText: 'Title *',
                    border: OutlineInputBorder(),
                  ),
                  items: titles.map((String title) {
                    return DropdownMenuItem<String>(
                      value: title,
                      child: Text(title),
                    );
                  }).toList(),
                  onChanged: (String? value) {
                    setState(() {
                      selectedTitle = value;
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a title.';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 15),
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
                  key: ValueKey(selectedDepartmentId),
                  initialValue: selectedDepartmentId,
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
          onPressed: isSaving ? null : saveSupervisor,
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
