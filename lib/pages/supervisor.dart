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
  String search = '';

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

  Future<void> deleteSupervisor(Map<String, dynamic> supervisor) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete supervisor?'),
        content: Text('Delete information for ${supervisor['title'] ?? ''} ${valueOf(supervisor, 'supervisor_name')}?'),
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
      await SupervisorService.deleteSupervisor(supervisorId: supervisor['id']?.toString()??'',);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Supervisor deleted.')),
      );

      await loadSupervisors();
    } catch (error){
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Unable to delete supervisor: '
          '${error.toString().replaceFirst('Exception: ', '')}',
        ),
      ),
    );
  }}

    List<Map<String, dynamic>> get searchsupervisor{
    final String query = search.trim().toLowerCase();
    if (query.isEmpty){
      return supervisors;
    }
    return supervisors.where((supervisor){
      final String title = supervisor['title']?.toString().toLowerCase()??'';
      final String supervisorName = supervisor['supervisor_name']?.toString().toLowerCase()??'';

      return title.contains(query)||supervisorName.contains(query);
    }).toList();
  }

  String valueOf(Map<String, dynamic> supervisor, String key) {
    final String value = supervisor[key]?.toString().trim() ?? '';

    return value.isEmpty ? '-' : value;
  }

  Widget buildContent() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
  if (searchsupervisor.isEmpty) {
  return const Center(
    child: Text('No matching found.'),
  );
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
          rows: searchsupervisor.map<DataRow>((Map<String, dynamic> supervisor) {
            return DataRow(
              cells: [
                DataCell(Text(valueOf(supervisor, 'id'))),
                DataCell(Text('${supervisor['title'] ?? ''} ${valueOf(supervisor, 'supervisor_name')}')),
                DataCell(Text(valueOf(supervisor, 'department_name'))),
                DataCell(
                  Row(mainAxisSize: MainAxisSize.min,
                  children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Color.fromARGB(255, 157, 181, 63)),
                    tooltip: 'Edit',
                    onPressed: () => editSupervisorForm(supervisor),),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    tooltip: 'Remove',
                    onPressed: () => deleteSupervisor(supervisor),
                  ),
                  ],)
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
            'Supervisor Information',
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
              child: SizedBox(width: double.infinity, child: buildContent()),
            ),
          ),
        ],
      ),
    );
  }
}
