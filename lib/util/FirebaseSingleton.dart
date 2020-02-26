import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'dart:async';
import 'dart:developer' as dev;

import 'package:flutter/services.dart';

class FirebaseUtil {
  static final FirebaseUtil _instance = FirebaseUtil();
  static FirebaseUtil getInstance() => _instance;

  final FirebaseAuth _fbAuth = FirebaseAuth.instance;
  final CloudFunctions _cFunc = CloudFunctions.instance;
  HttpsCallable _func;

  Stream<FirebaseUser> multiAuthStateChanged;
  Future<void> initComplete;
  FirebaseUser currentUser;

  FirebaseUtil() {
    initComplete =
        Future(() async => currentUser = await _fbAuth.currentUser());
    multiAuthStateChanged = _fbAuth.onAuthStateChanged.asBroadcastStream();
    multiAuthStateChanged.listen((u) => currentUser = u);
    _func = _cFunc.getHttpsCallable(functionName: 'createPrize');
  }

  Future<void> signIn(String email, String password) async {
    try {
      AuthResult result = await _fbAuth.signInWithEmailAndPassword(
          email: email, password: password);
    } on PlatformException catch (e) {
      dev.log(e.code);
      return Future.error('ERROR');
    }
  }

  Future<void> signUp(String email, String password) async {
    try {
      AuthResult result = await _fbAuth.createUserWithEmailAndPassword(
          email: email, password: password);
    } on PlatformException catch (e) {
      dev.log(e.code);
      return Future.error('ERROR');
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
}
