import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_config.dart';
import 'firestore_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseConfig);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Contactos con Firebase',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepPurple),
      home: const NotesPage(),
    );
  }
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});
  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  bool _isFavorite = false;
  final FirestoreService _service = FirestoreService();

  Future<void> _addNote() async {
    final text = _controller.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final favorite = _isFavorite;  
    if (text.isEmpty) return;
    await _service.addNote(text, phone, email, favorite);
    _controller.clear();
  }

  Future<void> _editNote(String id, String oldText, String oldPhone, String oldEmail, bool oldFavorite) async {
    
  final textCtrl = TextEditingController(text: oldText);
  final phoneCtrl = TextEditingController(text: oldPhone);
  final emailCtrl = TextEditingController(text: oldEmail);
  bool favorite = oldFavorite;

  final result = await showDialog<Map<String, String>>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Editar Contacto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: textCtrl,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            TextField(
              controller: phoneCtrl,
              decoration: const InputDecoration(labelText: 'Teléfono'),
            ),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            Row(
              children: [
                const Text('Favorito'),
                Checkbox(
                  value: favorite,
                  onChanged: (val) {
                    setState(() {
                      favorite = val ?? favorite;

                    });
                  },
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, {
                'name': textCtrl.text.trim(),
                'phone': phoneCtrl.text.trim(),
                'email': emailCtrl.text.trim(),
              });
            },
            child: const Text('Guardar'),
          ),
        ],
      );
    },
  );
  }

  Future<void> _deleteNote(String id) async {
    await _service.deleteNote(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contactos con Firebase')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: _controller,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                TextField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: 'Teléfono'),
                ),
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                Row(
                  children: [
                    const Text('Favorito'),
                    Checkbox(
                      value: _isFavorite,
                      onChanged: (val) {
                        setState(() {
                          _isFavorite = val ?? false;
                        });
                      },
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: _addNote,
                  child: const Text('Agregar Contacto'),
                ),
              ],
             
          ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _service.getNotesStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final conctacts = snapshot.data!.docs;
                if (conctacts.isEmpty) return const Center(child: Text('0 contactos'));
                
                return ListView.builder(
                  itemCount: conctacts.length,
                  itemBuilder: (context, index) {
                    final contact = conctacts[index];
                    final data = contact.data() as Map<String, dynamic>;
                    return ListTile(
                      title: Text(data['name'] ?? ''),
                      subtitle: Text('Tel: ${data['phone'] ?? ''}\nEmail: ${data['email'] ?? ''} ${data['favorite'] == true ? '✅' : ''}'), //el check lo saque de internet inge, https://www.wikihow.com/Check-Mark-Emoji#:~:text=Sending%20the%20%E2%9C%85%20or%20%E2%9C%94%EF%B8%8F,confirm%20that%20something%20is%20true.
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _editNote(contact.id, data['name'] ?? '' , data['phone'] ?? '', data['email'] ?? '', data['favorite'] ?? ''),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => _deleteNote(contact.id),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}