import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const List<Map<String, dynamic>> recentActivities = [
    {
      "icon": Icons.person_add,
      "title": "New Student Registered",
      "subtitle": "A new student record was added today.",
    },
    {
      "icon": Icons.edit,
      "title": "Student Data Updated",
      "subtitle": "Course information has been updated.",
    },
    {
      "icon": Icons.comment,
      "title": "Feedback Submitted",
      "subtitle": "A student submitted new feedback.",
    },
    {
      "icon": Icons.delete,
      "title": "Old Record Removed",
      "subtitle": "An outdated student record was deleted.",
    },
    {
      "icon": Icons.school,
      "title": "Course List Reviewed",
      "subtitle": "Student course details were checked.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[100],
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 10),

          const Text(
            "Hi, Admin 👋",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            "Welcome to Student Management Application",
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: dashboardCard(
                  icon: Icons.people,
                  title: "Students",
                  value: "120",
                  color: Colors.indigo,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: dashboardCard(
                  icon: Icons.book,
                  title: "Courses",
                  value: "8",
                  color: Colors.orange,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: dashboardCard(
                  icon: Icons.feedback,
                  title: "Feedback",
                  value: "35",
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: dashboardCard(
                  icon: Icons.assignment,
                  title: "Records",
                  value: "95",
                  color: Colors.purple,
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          const Text(
            "Quick Actions",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add),
                  label: const Text("Add Student"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.search),
                  label: const Text("Search"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          const Text(
            "Recent Activities",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recentActivities.length,
            itemBuilder: (context, index) {
              final item = recentActivities[index];

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigo,
                    child: Icon(
                      item["icon"],
                      color: Colors.white,
                    ),
                  ),
                  title: Text(item["title"]),
                  subtitle: Text(item["subtitle"]),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget dashboardCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(16),
        height: 120,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(title),
          ],
        ),
      ),
    );
  }
}