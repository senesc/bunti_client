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
  StreamController<Map<dynamic, dynamic>> _mainController =
      StreamController<Map<dynamic, dynamic>>();
  StreamController<Map<dynamic, dynamic>> _addController =
      StreamController<Map<dynamic, dynamic>>();
  StreamController<Map<dynamic, dynamic>> _deleteController =
      StreamController<Map<dynamic, dynamic>>();
  Stream<Map<dynamic, dynamic>> onPrizeChange;
  HttpsCallable _createFunc;
  HttpsCallable _deleteFunc;
  HttpsCallable _updateFunc;

  Map<dynamic, dynamic> prizes = Map<dynamic, dynamic>();

  PrizeUtil(this._fbUtil) {
    onPrizeChange = _mainController.stream.asBroadcastStream();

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
    prizes[e.snapshot.key] = e.snapshot.value;
    _mainController.sink.add(prizes);
  }

  void _addTransformer(Event e) {
    dev.log('add');
    prizes[e.snapshot.key] = e.snapshot.value;
    prizes[e.snapshot.key]['name'] ??= 'default';
    prizes[e.snapshot.key]['category'] ??= 'default';
    prizes[e.snapshot.key]['value'] ??= -1;
    _addController.sink.add({e.snapshot.key: e.snapshot.value});
    _mainController.sink.add(prizes);
  }

  List<Map<dynamic, dynamic>> _deleteTransformer(Event e) {
    prizes.remove(e.snapshot.key);
    _deleteController.sink.add({e.snapshot.key: e.snapshot.value});
    _mainController.sink.add(prizes);
  }

  Future<void> createPrize([dynamic data]) => _createFunc.call(data);
  Future<void> deletePrize([dynamic data]) => _deleteFunc.call(data);
  Future<void> updatePrize([dynamic data]) => _updateFunc.call(data);
}
