import 'dart:async';
import 'dart:developer' as dev;

import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:firebase_database/firebase_database.dart';

class UserUtil {
  final FirebaseUtil _fbUtil;
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  Future<bool> initComplete;

  StreamController<Map<dynamic, dynamic>> _mainController =
      StreamController<Map<dynamic, dynamic>>();
  Stream<Map<dynamic, dynamic>> onUserChange;
  StreamController<Map<dynamic, dynamic>> _addController =
      StreamController<Map<dynamic, dynamic>>();
  Stream<Map<dynamic, dynamic>> onUserAdd;
  StreamController<Map<dynamic, dynamic>> _updateController =
      StreamController<Map<dynamic, dynamic>>();
  Stream<Map<dynamic, dynamic>> onUserUpdate;

  Map<dynamic, dynamic> users = Map();

  UserUtil(this._fbUtil) {
    onUserChange = _mainController.stream.asBroadcastStream();
    onUserUpdate = _updateController.stream.asBroadcastStream();
    onUserAdd = _addController.stream.asBroadcastStream();

    _db
        .reference()
        .child('users')
        .onChildAdded
        .listen((e) => _updateTransformer(e, true));
    _db
        .reference()
        .child('users')
        .onChildChanged
        .listen((e) => _updateTransformer(e, false));

    initComplete = Future(() async {
      //TODO remove but carefully
      await _fbUtil.initComplete;
      return true;
    });
  }

  Future<void> updateName(String name) =>
      _db.reference().child('users/${_fbUtil.currentUser.uid}/name').set(name);
  Future<void> updateNick(String nick) =>
      _db.reference().child('users/${_fbUtil.currentUser.uid}/nick').set(nick);

  void _updateTransformer(Event e, bool isNew) async {
    if (!isNew) {
      var pic = users[e.snapshot.key]['profile_pic_url'];
      users[e.snapshot.key] = e.snapshot.value;
      users[e.snapshot.key]['profile_pic_url'] = pic;
    } else {
      users[e.snapshot.key] = e.snapshot.value;
    }
    if (isNew) {
      users[e.snapshot.key]['profile_pic_url'] =
          await _fbUtil.storage.getProfilePic(e.snapshot.key);
      _addController.sink.add({e.snapshot.key: e.snapshot.value});
    } else {
      _updateController.sink.add({e.snapshot.key: e.snapshot.value});
    }
    _mainController.sink.add(users);
  }
}
