import 'dart:async';
import 'dart:developer' as dev;

import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:firebase_database/firebase_database.dart';

class SessionUtil {
  final FirebaseUtil _fbUtil;
  final FirebaseDatabase _fbDb = FirebaseDatabase.instance;

  Map<String, Map<dynamic, dynamic>> sessions =
      Map<String, Map<dynamic, dynamic>>();
  Map<String, Map<dynamic, dynamic>> ongoingSession =
      Map<String, Map<dynamic, dynamic>>();

  StreamController<Map<String, Map<dynamic, dynamic>>> _mainController =
      StreamController<Map<String, Map<dynamic, dynamic>>>();
  Stream<Map<String, Map<dynamic, dynamic>>> onSessionEntryChange;
  StreamController<Map<String, Map<dynamic, dynamic>>> _addController =
      StreamController<Map<String, Map<dynamic, dynamic>>>();
  Stream<Map<String, Map<dynamic, dynamic>>> onSessionEntryAdd;
  StreamController<Map<String, Map<dynamic, dynamic>>> _updateController =
      StreamController<Map<String, Map<dynamic, dynamic>>>();
  Stream<Map<String, Map<dynamic, dynamic>>> onUserUpdate;
  StreamController<Map<String, Map<dynamic, dynamic>>> _mainOngoingController =
      StreamController<Map<String, Map<dynamic, dynamic>>>();
  Stream<Map<String, Map<dynamic, dynamic>>> onOngoingChange;

  SessionUtil(this._fbUtil) {
    onSessionEntryChange = _mainController.stream.asBroadcastStream();
    onSessionEntryAdd = _addController.stream.asBroadcastStream();
    onUserUpdate = _updateController.stream.asBroadcastStream();
    onOngoingChange = _mainOngoingController.stream.asBroadcastStream();

    _fbDb
        .reference()
        .child('sessions')
        .onChildAdded
        .listen((e) => _updateTransformer(e, true));
    _fbDb
        .reference()
        .child('sessions')
        .onChildChanged
        .listen((e) => _updateTransformer(e, false));

    _fbDb
        .reference()
        .child('ongoing')
        .onChildAdded
        .listen((e) => _ongoingUpdateTransformer(e, true));
    _fbDb
        .reference()
        .child('ongoing')
        .onChildChanged
        .listen((e) => _ongoingUpdateTransformer(e, false));
  }

  void _updateTransformer(Event e, bool isNew) {
    sessions[e.snapshot.key.toString()] = e.snapshot.value;
    isNew
        ? _addController.sink.add({e.snapshot.key: e.snapshot.value})
        : _updateController.sink.add({e.snapshot.key: e.snapshot.value});
    dev.log('sess: $isNew ${e.snapshot.key} ${e.snapshot.value}');
    _mainController.sink.add(sessions);
  }

  void _ongoingUpdateTransformer(Event e, bool isNew) {
    ongoingSession[e.snapshot.key.toString()] = e.snapshot.value;
    dev.log('ongoing: $isNew ${e.snapshot.key} ${e.snapshot.value}');
    _mainOngoingController.sink.add(ongoingSession);
  }

  Future<void> changeOngoingFromIndex(int uI, int pI, int value) async {
    var uid = _fbUtil.users.users.keys.elementAt(uI);
    var pid = _fbUtil.prizes.prizes.keys.elementAt(pI);
    int newVal = ongoingSession.containsKey(uid) ? ongoingSession[uid][pid] : 0;
    if (newVal >= 0) {
      await _fbDb.reference().child('ongoing/${uid}').update({pid: newVal});
    }
  }

  Future<void> setApproval(String sid, bool value) {
    return _fbDb
        .reference()
        .child('sessions/$sid/approval/${_fbUtil.currentUser.uid}')
        .set(value);
  }
}
