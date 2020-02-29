import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:async';
import 'dart:developer' as dev;

import 'package:flutter/services.dart';

class FirebaseUtil {
  static final FirebaseUtil _instance = FirebaseUtil();
  static FirebaseUtil getInstance() => _instance;

  final FirebaseAuth _fbAuth = FirebaseAuth.instance;
  final CloudFunctions _cFunc = CloudFunctions.instance;
  final FirebaseDatabase _fbDB = FirebaseDatabase.instance;
  final FirebaseStorage _fbStor = FirebaseStorage();
  HttpsCallable _func;

  Stream<FirebaseUser> multiAuthStateChanged;
  Future<void> initComplete;
  FirebaseUser currentUser;

  String downloadUrl;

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

  Future<String> uploadProfilePic([File f]) async {
    f ??= await FilePicker.getFile();
    final StorageReference ref = _fbStor
        .ref()
        .child('profilepics')
        .child(currentUser.uid)
        .child('profilepic.jpeg');
    dev.log('/profilepics/${currentUser.uid}/profilepic.jpeg');
    final StorageUploadTask uploadTask = ref.putFile(
      f,
      StorageMetadata(contentType: 'image/jpeg'),
    );
    await uploadTask.onComplete;
    await Future.delayed(Duration(seconds: 4));
    if (uploadTask.isSuccessful) {
      downloadUrl = await _fbStor
          .ref()
          .child('profilepics')
          .child(currentUser.uid)
          .child('profilepic_256x256.jpeg')
          .getDownloadURL();
    }
    return downloadUrl;
  }

  Future<String> getProfilePic([String uid]) async {
    uid ??= currentUser.uid;
    try {
      downloadUrl = await _fbStor
          .ref()
          .child('profilepics')
          .child(uid)
          .child('profilepic_256x256.jpeg')
          .getDownloadURL();
    } catch (e) {
      dev.log('ERR_PROFILEPIC_NOT_FOUND');
      return null;
    }
  }

  Future<int> getLatestBuildNumber() async {
    return (await _fbDB.reference().child('latest_version_buildnumber').once())
        .value;
  }

  Future<void> sendEmailVerification() async =>
      (await _fbAuth.currentUser())?.sendEmailVerification();
  Future<bool> isEmailVerified() async =>
      (await _fbAuth.currentUser())?.isEmailVerified;

  Future<void> createPrize([dynamic data]) =>
      _func.call({'name': 'marchetto', 'value': 32});
}
