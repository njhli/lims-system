import 'package:flutter/material.dart';

import '../call/supervisor_service.dart';
import '../forms/frmsupervisor.dart';

class SupervisorManagementPage extends StatefulWidget {
  const SupervisorManagementPage({super.key});

  @override
  State<SupervisorManagementPage> createState() =>
      _SupervisorManagementPageState();
}

class _SupervisorManagementPageState extends State<SupervisorManagementPage> {
  List<Map<String, dynamic>> supervisors = [];

  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadSupervisors();
  }

  Future<void> loadSupervisors() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final List<Map<String, dynamic>> result =
          await SupervisorService.getSupervisors();

      if (!mounted) {
        return;
      }

      setState(() {
        supervisors = result;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
        errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> openSupervisorForm() async {
    final bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const FrmSupervisor();
      },
    );

    if (result == true) {
      await loadSupervisors();
    }
  }

  Future<void> editSupervisorForm( Map<String, dynamic> supervisor,) async {
    final bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return FrmSupervisor(supervisor:supervisor);
      },
    );

    if (result == true) {
      await loadSupervisors();
    }
  }

  String valueOf(Map<String, dynamic> supervisor, String key) {
    final String value = supervisor[key]?.toString().trim() ?? '';

    return value.isEmpty ? '-' : value;
  }

  Widget buildContent() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 70, color: Colors.red),
            const SizedBox(height: 10),
            Text(errorMessage, textAlign: TextAlign.center),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: loadSupervisors,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (supervisors.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.people_outline, size: 80, color: Colors.grey),
            const SizedBox(height: 15),
            const Text(
              'No Supervisor Added Yet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text("Click 'Add Supervisor' to register a supervisor."),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: openSupervisorForm,
              icon: const Icon(Icons.person_add),
              label: const Text('Add Supervisor'), //add sv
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
          headingRowColor: MaterialStateProperty.all(Colors.indigo.shade50),
          border: TableBorder.all(color: Colors.grey.shade300),
          columns: const [
            DataColumn(label: Text('ID')),
            DataColumn(label: Text('Supervisor Name')),
            DataColumn(label: Text('Department')),
            DataColumn(label: Text('action')),
          ],
          rows: supervisors.map<DataRow>((Map<String, dynamic> supervisor) {
            return DataRow(
              cells: [
                DataCell(Text(valueOf(supervisor, 'id'))),
                DataCell(Text('${supervisor['title'] ?? ''} ${valueOf(supervisor, 'supervisor_name')}')),
                DataCell(Text(valueOf(supervisor, 'department_name'))),
                DataCell(
                  IconButton(
                    icon: const Icon(Icons.edit, color: Color.fromARGB(255, 157, 181, 63)),
                    tooltip: 'Edit Supervisor',
                    onPressed: () => editSupervisorForm(supervisor),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade100,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Supervisor Management',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            '${supervisors.length} supervisor(s)',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: isLoading ? null : loadSupervisors,
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh'),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: openSupervisorForm,
                icon: const Icon(Icons.person_add),
                label: const Text('Add Supervisor'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Card(
              child: SizedBox(width: double.infinity, child: buildContent()),
            ),
          ),
        ],
      ),
    );
  }
}
