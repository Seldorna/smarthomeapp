import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> cleanExpiredPins(Map<String, dynamic> data) async {
  List pins = data['guestPins'] ?? [];

  int now = DateTime.now().millisecondsSinceEpoch;

  List validPins = pins.where((p) {
    return p['expiresAt'] > now;
  }).toList();

  // Only update if something changed
  if (validPins.length != pins.length) {
    await FirebaseFirestore.instance
        .collection('devices')
        .doc('door')
        .update({'guestPins': validPins});
  }
}

class DoorScreen extends StatelessWidget {
  const DoorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Door Control")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: StreamBuilder(
          stream: FirebaseFirestore.instance
              .collection('devices')
              .doc('door')
              .snapshots(),
          builder: (context, snapshot) {

            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            var data = snapshot.data!.data() as Map<String, dynamic>;

            // 🔥 CLEAN EXPIRED PINS
            cleanExpiredPins(data);

            bool locked = data['locked'];
            String pin = data['pin'] ?? "----";

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // 🚪 STATUS CARD
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: locked ? Colors.red : Colors.green,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Door Status",
                          style: TextStyle(color: Colors.white)),
                      Text(
                        locked ? "Locked" : "Unlocked",
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 🔘 LOCK SWITCH
                SwitchListTile(
                  title: const Text("Lock / Unlock Door"),
                  value: locked,
                  onChanged: (val) {
                    FirebaseFirestore.instance
                        .collection('devices')
                        .doc('door')
                        .update({'locked': val});
                  },
                ),

                const SizedBox(height: 20),

                // 🔐 CURRENT PIN
                Text("Current PIN: $pin"),

                const SizedBox(height: 10),

                ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        TextEditingController pinController =
                            TextEditingController();

                        return AlertDialog(
                          title: const Text("Change PIN"),
                          content: TextField(
                            controller: pinController,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: "New PIN"),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: const Text("Cancel"),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                FirebaseFirestore.instance
                                    .collection('devices')
                                    .doc('door')
                                    .update({
                                  'pin': pinController.text.trim()
                                });

                                Navigator.pop(context);
                              },
                              child: const Text("Save"),
                            )
                          ],
                        );
                      },
                    );
                  },
                  child: const Text("Change PIN"),
                ),

                  const SizedBox(height: 20),

                  const Text("Guest Access", style: TextStyle(fontWeight: FontWeight.bold)),

                  const SizedBox(height: 10),

                  ElevatedButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) {
                          TextEditingController pinController = TextEditingController();

                          return AlertDialog(
                            title: const Text("Create Guest PIN"),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextField(
                                  controller: pinController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(labelText: "PIN"),
                                ),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text("Cancel"),
                              ),
                              ElevatedButton(
                                onPressed: () async {
                                  final newPin = {
                                    "pin": pinController.text.trim(),
                                    "expiresAt": DateTime.now()
                                        .add(const Duration(hours: 24))
                                        .millisecondsSinceEpoch
                                  };

                                  var docRef = FirebaseFirestore.instance
                                      .collection('devices')
                                      .doc('door');

                                  var snapshot = await docRef.get();
                                  var data = snapshot.data();

                                  List guestPins = data?['guestPins'] ?? [];

                                  guestPins.add(newPin);

                                  await docRef.update({'guestPins': guestPins});

                                  Navigator.pop(context);
                                },
                                child: const Text("Save"),
                              )
                            ],
                          );
                        },
                      );
                    },
                    child: const Text("Add Guest PIN"),
                  ),
                 const SizedBox(height: 20),

                const Text("Active Guest PINs"),

                StreamBuilder(
                  stream: FirebaseFirestore.instance
                      .collection('devices')
                      .doc('door')
                      .snapshots(),
                  builder: (context, snapshot) {

                    if (!snapshot.hasData) return const SizedBox();

                    var data = snapshot.data!;
                    List pins = data['guestPins'] ?? [];

                    return Column(
                      children: pins.map<Widget>((p) {
                        DateTime expiry =
                            DateTime.fromMillisecondsSinceEpoch(p['expiresAt']);

                        return ListTile(
                          leading: const Icon(Icons.key),
                          title: Text("PIN: ${p['pin']}"),
                          subtitle: Text("Expires: $expiry"),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}