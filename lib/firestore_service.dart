import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  //crear nota

  Future<void> addNote(String text, String phone, String email, bool favorite) async{
    await _db.collection('contacts').add({
      'name': text,
      'phone': phone,
      'createdAt': DateTime.now(),
      'email': email,
      'favorite': favorite,
    });
  } 
  Stream<QuerySnapshot> getNotesStream() {
    return _db.collection('contacts').orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> updateNote(String id, String text, String phone, String email, bool favorite) async{
    await _db.collection('contacts').doc(id).update({
      'name': text,
      'phone': phone,
      'email': email,
      'favorite': favorite,
    });
  } 
  Future<void> deleteNote(String id) async{
    await _db.collection('contacts').doc(id).delete();
  }
}