import 'dart:async';
import 'dart:developer' as dev;

import 'package:bunti_client/util/firebase/PrizeUtil.dart';
import 'package:bunti_client/util/firebase/StorageUtil.dart';
import 'package:bunti_client/util/firebase/UserUtil.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/services.dart';

class FirebaseUtil {
  static final FirebaseUtil _instance = FirebaseUtil();
  static FirebaseUtil getInstance() => _instance;

  final FirebaseAuth _fbAuth = FirebaseAuth.instance;
  UserUtil users;
  StorageUtil storage;
  PrizeUtil prizes;
  final CloudFunctions _cFunc = CloudFunctions.instance;
  HttpsCallable _func;

  Stream<FirebaseUser> onAuthStateChanged;
  Future<bool> initComplete;
  FirebaseUser currentUser;

  FirebaseUtil() {
    users = UserUtil(this);
    storage = StorageUtil(this);
    prizes = PrizeUtil(this);
    initComplete = Future(() async {
      currentUser = await _fbAuth.currentUser();
      onAuthStateChanged = _fbAuth.onAuthStateChanged.asBroadcastStream();
      onAuthStateChanged.listen((u) => currentUser = u);
      _func = _cFunc.getHttpsCallable(functionName: 'createPrize');
      return true;
    });
  }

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

  Future<void> sendEmailVerification() async =>
      (await _fbAuth.currentUser())?.sendEmailVerification();
  Future<bool> isEmailVerified() async =>
      (await _fbAuth.currentUser())?.isEmailVerified;

  Future<void> createPrize([dynamic data]) =>
      _func.call({'name': 'marchetto', 'value': 32});

  Future<int> getLatestBuildNumber() async {
    int ver = (await FirebaseDatabase.instance
            .reference()
            .child('config/latest_version_buildnumber')
            .once())
        .value;
    return ver;
  }

  Future<String> getLatestBuildName() async {
    return (await FirebaseDatabase.instance
            .reference()
            .child('config/latest_version_name')
            .once())
        .value;
  }
            .once())
        .value;
  }
}
