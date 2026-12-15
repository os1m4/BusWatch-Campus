import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/report.dart';
class FirestoreService {
  final _db = FirebaseFirestore.instance;
  CollectionReference<Map<String,dynamic>> get _reports => _db.collection('reports');
  Stream<List<Report>> watchReports() => _reports.snapshots().map((s)=>s.docs.map((d)=>Report.fromMap(d.data())).toList()..sort((a,b)=>b.createdAt.compareTo(a.createdAt)));
  Future<void> publish(Report report) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if(uid == null || uid != report.userId) throw StateError('Connexion requise');
    await _reports.doc(report.id).set(report.toMap());
  }
  String newId() => _reports.doc().id;
}
