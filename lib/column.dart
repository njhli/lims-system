import 'package:flutter/material.dart';
import 'pages/home.dart';
import 'pages/analytical_instrument.dart';
import 'pages/student_management.dart';
import 'pages/booking_management.dart';
//import 'pages/usage_report.dart';
import 'pages/supervisor.dart';

class ColumnPage extends StatefulWidget {
  const ColumnPage({super.key});

  @override
  State<ColumnPage> createState() => _ColumnPageState();
}

class _ColumnPageState extends State<ColumnPage> {
  int currentIndex = 0;

  final List<Widget> pages = const [
    HomePage(),
    AnalyticalManagementPage(),
    StudentManagementPage(),
    BookingManagementPage(),
   // UsageReportPage(),
    SupervisorManagementPage(),
  ];

  final List<String> titles = const [
    "Home",
    "Analytical Instrument",
    "Student Management",
    "Instrument Usage",
   // "Usage Report",
    "Supervisor",
  ];

  void changePage(int index) {
    setState(() {
      currentIndex = index;
    });
  }

  void logout() {
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[currentIndex]),
        centerTitle: true,
        backgroundColor: Colors.indigo,
      ),
      body: Row(
        children: [
          SizedBox(
            width: 250,
            child: Material(
              elevation: 2,
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
                    color: Colors.indigo,
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.science, size: 48, color: Colors.white),
                        SizedBox(height: 10),
                        Text(
                          'Instrument Management',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.home),
                          title: const Text('Home'),
                          selected: currentIndex == 0,
                          onTap: () => changePage(0),
                        ),
                        ExpansionTile(
                          leading: const Icon(Icons.science),
                          title: const Text('Analytical Instrument'),
                          initiallyExpanded:
                              currentIndex == 1 ||
                              currentIndex == 2 ||
                              currentIndex == 5,
                          childrenPadding: const EdgeInsets.only(left: 20),
                          children: [
                            ListTile(
                              title: const Text('Instrument List'),
                              selected: currentIndex == 1,
                              onTap: () => changePage(1),
                            ),
                            ExpansionTile(
                              title: const Text('Registration'),
                              initiallyExpanded:
                                  currentIndex == 2 || currentIndex == 5,
                              childrenPadding: const EdgeInsets.only(left: 20),
                              children: [
                                ListTile(
                                  title: const Text('Student Registration'),
                                  selected: currentIndex == 2,
                                  onTap: () => changePage(2),
                                ),
                                ListTile(
                                  title: const Text('Supervisor Registration'),
                                  selected: currentIndex == 5,
                                  onTap: () => changePage(4),
                                ),
                              ],
                            ),
                          ],
                        ),
                        ListTile(
                          leading: const Icon(Icons.event_note),
                          title: const Text('Instrument Usage'),
                          selected: currentIndex == 3,
                          onTap: () => changePage(3),
                        ),
/*
                        ListTile(
                          leading: const Icon(Icons.assessment),
                          title: const Text('Usage Report'),
                          selected: currentIndex == 4,
                          onTap: () => changePage(4),
                        ),
                        */
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text('Logout'),
                    onTap: logout,
                  ),
                ],
              ),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: pages[currentIndex]),
        ],
      ),
    );
  }
}
