import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Reports")),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('logs')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var logs = snapshot.data!.docs;

          if (logs.isEmpty) {
            return const Center(child: Text("No logs yet"));
          }

          return ListView.builder(
            itemCount: logs.length,
            itemBuilder: (context, index) {
              var log = logs[index];

              return ListTile(
                leading: const Icon(Icons.warning),
                title: Text("${log['type']} - ${log['location']}"),
                subtitle: Text(log['status']),
                trailing: Text(
                  DateTime.fromMillisecondsSinceEpoch(
                          log['timestamp'])
                      .toString(),
                  style: const TextStyle(fontSize: 10),
                ),
              );
            },
          );
        },
      ),
    );
  }
}