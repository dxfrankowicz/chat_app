import 'package:chat_app/data/user_data.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chat_app/di/di_config.dart';
import '../models/app_user.dart';

class FirestoreUserService {
  final _firestoreUsers = FirebaseFirestore.instance.collection('users').withConverter(
      fromFirestore: (DocumentSnapshot<Map<String, dynamic>> snapshot, SnapshotOptions? snapshotOptions) {
        final json = snapshot.data()!;
        return AppUser.fromJson(json);
      },
      toFirestore: (AppUser appUser, _) => appUser.toJson());

  Future<void> addOrSetUser(AppUser c) async {
    return _firestoreUsers.doc(c.uid).set(c);
  }

  Future<QuerySnapshot<AppUser>> getAllUsers() async {
    return _firestoreUsers.where('uid', isNotEqualTo: getIt<AppUserRepository>().user?.uid).get();
  }

  Future<DocumentSnapshot<AppUser>> getUserByUid(String uid) async {
    return await _firestoreUsers.doc(uid).get();
  }

  Stream<List<AppUser>> searchUsersByUsername(String query) {
    return _firestoreUsers
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.data()).toList());
  }
}
