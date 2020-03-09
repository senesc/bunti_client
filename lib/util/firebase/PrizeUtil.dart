import 'dart:async';
import 'dart:developer' as dev;

import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_database/firebase_database.dart';

class PrizeUtil {
  final FirebaseUtil _fbUtil;
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  final CloudFunctions _cFunc = CloudFunctions.instance;
  Future<bool> initComplete;
  StreamController<List<Map<dynamic, dynamic>>> _controller =
      StreamController<List<Map<dynamic, dynamic>>>();
  Stream<List<Map<dynamic, dynamic>>> onPrizeChange;
  HttpsCallable _createFunc;
  HttpsCallable _deleteFunc;
  HttpsCallable _updateFunc;

  List<Map<dynamic, dynamic>> prizes = List<Map<dynamic, dynamic>>();

  PrizeUtil(this._fbUtil) {
    onPrizeChange = _controller.stream.asBroadcastStream();

    initComplete = Future(() async {
      await _fbUtil.initComplete;
      _db
          .reference()
          .child('prizes')
          .onChildAdded
          .listen((e) => _addTransformer(e));
      _db
          .reference()
          .child('prizes')
          .onChildChanged
          .listen((e) => _updateTransformer(e));
      _db
          .reference()
          .child('prizes')
          .onChildRemoved
          .listen((e) => _deleteTransformer(e));
      return prizes != null;
    });
    _createFunc = _cFunc.getHttpsCallable(functionName: 'createPrize');
    _deleteFunc = _cFunc.getHttpsCallable(functionName: 'deletePrize');
    _updateFunc = _cFunc.getHttpsCallable(functionName: 'updatePrize');
  }

  List<Map<dynamic, dynamic>> _updateTransformer(Event e) {
    dev.log('upd');
    Map<dynamic, dynamic> changedUser =
        prizes.singleWhere((p) => p['id'] == e.snapshot.key);
    changedUser.addAll(e.snapshot.value);
    _controller.sink.add(prizes);
  }

  void _addTransformer(Event e) {
    dev.log('add');
    Map<dynamic, dynamic> newPrize =
        Map<dynamic, dynamic>.from(e.snapshot.value);
    newPrize['id'] = e.snapshot.key;
    newPrize['name'] ??= 'default';
    newPrize['category'] ??= 'default';
    newPrize['value'] ??= -1;
    prizes.add(newPrize);
    _controller.sink.add(prizes);
  }

  List<Map<dynamic, dynamic>> _deleteTransformer(Event e) {
    prizes.removeWhere((p) => p['id'] == e.snapshot.key);
    _controller.sink.add(prizes);
  }

  Future<void> createPrize([dynamic data]) => _createFunc.call(data);
  Future<void> deletePrize([dynamic data]) => _deleteFunc.call(data);
  Future<void> updatePrize([dynamic data]) => _updateFunc.call(data);
}
