import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:ecoquest_app/models/services/friends_service.dart';
import 'package:ecoquest_app/models/friend_model.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
    
    FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
    FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
  });

  test('searchUsers', () async {
    final service = FriendsService(); 

    await FirebaseFirestore.instance.collection('users').doc('friend_999').set({
      'first_name': 'Carlos',
      'last_name': 'Cruz',
      'email': 'carlos@ecoquest.com',
    });

    final results = await service.searchUsers('Carlos');

    expect(results.length, 1);
    expect(results.first.email, 'carlos@ecoquest.com');
  });
}