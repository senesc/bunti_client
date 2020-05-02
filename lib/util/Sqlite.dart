import 'dart:async';
import 'dart:core';
import 'dart:developer' as dev;

import 'firebase/FirebaseSingleton.dart';
import 'package:firebase_database/firebase_database.dart';
//import 'package:sqflite/sqflite.dart';

class SqlSingleton {
  static final SqlSingleton _instance = SqlSingleton();
  static get instance => _instance;

  final FirebaseUtil _fbUtil = FirebaseUtil.getInstance();

  FirebaseDatabase _fbDb = FirebaseDatabase.instance;
  Future<bool> initComplete;

  Map<String, Map<String, dynamic>> session = Map<String, Map<String, dynamic>>();
  SqlSingleton() {
  }
}
