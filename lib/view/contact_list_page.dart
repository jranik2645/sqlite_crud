import 'package:flutter/material.dart';

import '../db_helper/my_db_helper.dart';
import '../model/contact.dart';
import 'addEditContactPage.dart';

class ContactListPage extends StatefulWidget {
  const ContactListPage({super.key});

  @override
  State<ContactListPage> createState() => _ContactListPageState();
}

class _ContactListPageState extends State<ContactListPage> {
  List<Contact> _contacts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    setState(() => _loading = true);
    final list = await MyDbHelper.readContact();
    setState(() {
      _contacts = list;
      _loading = false;
    });
  }

  Future<void> _deleteContact(int id) async {
    await MyDbHelper.deletedContact(id);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Contact deleted')));
    await _loadContacts();
  }

  void _openAddEdit([Contact? contact]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddEditContactPage(contact: contact)),
    ).then((_) => _loadContacts());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contacts')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _contacts.isEmpty
          ? const Center(child: Text('No contacts yet'))
          : ListView.builder(
              itemCount: _contacts.length,
              itemBuilder: (context, index) {
                final c = _contacts[index];
                return ListTile(
                  title: Text(c.name),
                  subtitle: Text(c.phone),
                  onTap: () => _openAddEdit(c), // edit on tap
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Confirm delete'),
                        content: Text('Delete ${c.name}?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              _deleteContact(c.id!);
                            },
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddEdit(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

