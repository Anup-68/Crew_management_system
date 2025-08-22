import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class UserManagement extends StatefulWidget {
  const UserManagement({super.key});

  @override
  State<UserManagement> createState() => _UserManagementState();
}

class _UserManagementState extends State<UserManagement> {
  void _editUser(BuildContext context, String userId, String currentName,
      String currentRole) {
    final nameController = TextEditingController(text: currentName);
    final joiningPortController = TextEditingController();
    final signOffPortController = TextEditingController();
    final vessalController = TextEditingController();
    DateTime? joiningDate;
    DateTime? signOffDate;

    String role = [
      'Chief Officer',
      '2nd Officer',
      'Cook',
      'Oiler',
      'Bosan',
      'AB Seaman',
    ].contains(currentRole)
        ? currentRole
        : '';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit User'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: role.isNotEmpty ? role : null,
                    decoration: const InputDecoration(labelText: 'Role'),
                    items: [
                      'Chief Officer',
                      '2nd Officer',
                      'Cook',
                      'Oiler',
                      'Bosan',
                      'AB Seaman',
                    ]
                        .map((roleOption) => DropdownMenuItem(
                              value: roleOption,
                              child: Text(roleOption),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          role = val;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: vessalController,
                    decoration: const InputDecoration(labelText: 'Vessel Name'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: joiningPortController,
                    decoration:
                        const InputDecoration(labelText: 'Joining Port'),
                  ),
                  TextField(
                    controller: signOffPortController,
                    decoration:
                        const InputDecoration(labelText: 'Sign Off Port'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text("Joining Date: "),
                      TextButton(
                        child: Text(joiningDate == null
                            ? 'Select'
                            : joiningDate!.toLocal().toString().split(' ')[0]),
                        onPressed: () async {
                          DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setState(() {
                              joiningDate = picked;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Text("Sign Off Date: "),
                      TextButton(
                        child: Text(signOffDate == null
                            ? 'Select'
                            : signOffDate!.toLocal().toString().split(' ')[0]),
                        onPressed: () async {
                          DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setState(() {
                              signOffDate = picked;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                // Update user document
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(userId)
                    .update({
                  'name': nameController.text.trim(),
                  'role': role,
                });

                // Add/Update journey details
                await FirebaseFirestore.instance
                    .collection('journey_details')
                    .doc(userId)
                    .set({
                  'joining_port': joiningPortController.text.trim(),
                  'sign_off_port': signOffPortController.text.trim(),
                  'joining_date': joiningDate?.toIso8601String(),
                  'sign_off_date': signOffDate?.toIso8601String(),
                  'user_id': userId,
                  'vessel': vessalController.text.trim(),
                });

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('User updated successfully.')),
                  );
                }
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: ${e.toString()}')),
                );
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _removeUser(BuildContext context, String userId) async {
    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm'),
        content: const Text('Are you sure you want to remove this user?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Remove')),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .delete();
        await FirebaseFirestore.instance
            .collection('journey_details')
            .doc(userId)
            .delete();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User removed.')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Management')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No users found.'));
          }

          final users = snapshot.data!.docs;

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final doc = users[index];
              final userId = doc.id;
              final name = doc['name'] ?? 'Unknown';
              final email = doc['email'] ?? 'Unknown';
              final role = doc['role'] ?? '';

              return ListTile(
                leading: const Icon(Icons.person),
                title: Text(name),
                subtitle: Text('Email: $email\nRole: $role'),
                isThreeLine: true,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _editUser(context, userId, name, role),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _removeUser(context, userId),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
