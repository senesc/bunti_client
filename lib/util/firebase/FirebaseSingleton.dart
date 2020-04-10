import 'dart:async';
import 'dart:developer' as dev;

import 'package:bunti_client/util/firebase/PrizeUtil.dart';
import 'package:bunti_client/util/firebase/SessionUtil.dart';
import 'package:bunti_client/util/firebase/StorageUtil.dart';
import 'package:bunti_client/util/firebase/UserUtil.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/services.dart';

class FirebaseUtil {
  static final FirebaseUtil _instance = FirebaseUtil();
  static FirebaseUtil getInstance() => _instance;

  final FirebaseAuth _fbAuth = FirebaseAuth.instance;
  UserUtil users;
  PrizeUtil prizes;
  SessionUtil sessions;

  Stream<FirebaseUser> onAuthStateChanged;
  Future<bool> initComplete;
  FirebaseUser currentUser;
  Future<bool> enableEditPrizes;

  FirebaseUtil() {
    onAuthStateChanged = _fbAuth.onAuthStateChanged.asBroadcastStream();
    users = UserUtil(this);
    prizes = PrizeUtil(this);
    sessions = SessionUtil(this);

    enableEditPrizes = Future(() async {
      return await getConfig('enable_editprize_view');
    });

    initComplete = Future(() async {
      currentUser = await _fbAuth.currentUser();
      onAuthStateChanged.listen((u) => currentUser = u);
      return true;
    });
  }

  /*
      BASIC LOGIN FUNCTIONS
  */

  Future<void> signIn(String email, String password) async {
    try {
      await _fbAuth.signInWithEmailAndPassword(
          email: email, password: password);
    } on PlatformException catch (e) {
      dev.log(e.code);
      return Future.error(e.code);
    }
  }

  Future<void> signUp(String email, String password) async {
    try {
      await _fbAuth.createUserWithEmailAndPassword(
          email: email, password: password);
    } on PlatformException catch (e) {
      dev.log(e.code);
      return Future.error(e.code);
    }
  }

  Future<void> signOut() async {
    await _fbAuth.signOut();
  }

  /*
      REMOTE CONFIG FUNCTIONS
  */

  Future<dynamic> getConfig(String name) async {
    return (await FirebaseDatabase.instance
            .reference()
            .child('config/${name}')
            .once())
        .value;
  }
}
