import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/alert_banner.dart';
import '../door/door_screen.dart';
import '../reports/reports_screen.dart';
import '../../services/database_service.dart';
import '../alerts/alerts_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Color getColor(String status) {
    return status == "SAFE" ? Colors.green : Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Smart Home")),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Text(
                "Smart Home",
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text("Dashboard"),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.warning),
              title: const Text("Alerts"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AlertsScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.lightbulb),
              title: const Text("Lighting"),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.lock),
              title: const Text("Door Control"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DoorScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.bar_chart),
              title: const Text("Reports"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReportsScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Settings"),
              onTap: () {},
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            children: [
              // 🚨 ALERT STREAM
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance.collection('sensors').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const SizedBox();
                  }

                  final db = DatabaseService();
                  final alerts = <String>[];
                  for (var doc in snapshot.data!.docs) {
                    var data = doc.data();

                    if (data['status'] == "LEAK") {
                      alerts.add("${doc.id} ALERT!");

                      db.logEvent(
                        type: "Leak",
                        location: doc.id,
                        status: "Active",
                      );
                    }

                    if (data['status'] == 1) {
                      alerts.add("${doc.id} MOTION!");

                      db.logEvent(
                        type: "Motion",
                        location: doc.id,
                        status: "Detected",
                      );
                    }
                  }

                  if (alerts.isEmpty) return const SizedBox();

                  return Column(
                    children: alerts.map((e) => AlertBanner(message: e)).toList(),
                  );
                },
              ),

              const SizedBox(height: 10),

              // 🔥 SENSOR GRID
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      children: [
                        StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                          stream: FirebaseFirestore.instance.collection('sensors').doc('gas').snapshots(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData || !snapshot.data!.exists) {
                              return const Center(child: CircularProgressIndicator());
                            }

                            final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
                            final status = data['status']?.toString() ?? 'UNKNOWN';
                            final value = data['value']?.toString() ?? '0';

                            return CustomCard(
                              title: 'Gas',
                              value: value,
                              icon: Icons.local_fire_department,
                              color: getColor(status),
                            );
                          },
                        ),
                        sensorTile('water_kitchen', 'Kitchen', Icons.water_drop),
                        sensorTile('water_bathroom', 'Bathroom', Icons.bathroom),
                        motionTile('motion_bedroom', 'Bedroom Motion'),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // 💡 LIGHT CONTROL
              StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance.collection('devices').doc('lights').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || !snapshot.data!.exists) {
                    return const SizedBox();
                  }

                  final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};

                  return Column(
                    children: [
                      buildSwitch('Bedroom', 'bedroom', data),
                      buildSwitch('Kitchen', 'kitchen', data),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget sensorTile(String doc, String title, IconData icon) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('sensors')
          .doc(doc)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return CustomCard(
            title: title,
            value: 'No Data',
            icon: icon,
            color: Colors.grey,
          );
        }

        final data = snapshot.data!.data() as Map<String, dynamic>;
        final status = data['status']?.toString() ?? 'UNKNOWN';

        return CustomCard(
          title: title,
          value: status,
          icon: icon,
          color: status == 'SAFE' ? Colors.green : Colors.red,
        );
      },
    );
  }

  Widget motionTile(String doc, String title) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('sensors')
          .doc(doc)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.exists) return const Center(child: CircularProgressIndicator());

        final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
        final motion = data['status'] is int ? data['status'] as int : 0;

        return CustomCard(
          title: title,
          value: motion == 1 ? "Detected" : "None",
          icon: Icons.motion_photos_on,
          color: motion == 1 ? Colors.orange : Colors.green,
        );
      },
    );
  }

  Widget buildSwitch(String label, String key, Map<String, dynamic> data) {
    return SwitchListTile(
      title: Text(label),
      value: data[key] as bool? ?? false,
      onChanged: (val) {
        if (val == null) return;
        FirebaseFirestore.instance
            .collection('devices')
            .doc('lights')
            .update({key: val});
      },
    );
  }
}