import 'dart:async';
import 'dart:developer' as dev;
import 'dart:io';

import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';

class UserUtil {
  final FirebaseUtil _fbUtil;
  final FirebaseDatabase _fbDb = FirebaseDatabase.instance;
  final FirebaseStorage _fbStor = FirebaseStorage.instance;

  StreamController<Map<dynamic, dynamic>> _userController = StreamController<Map<dynamic, dynamic>>();
  Stream<Map<dynamic, dynamic>> onUserChange;

  Map<dynamic, dynamic> users = Map();
  List<String> sortedUids = List<String>();

  UserUtil(this._fbUtil) {
    onUserChange = _userController.stream.asBroadcastStream();

    _fbDb.reference().child('users')..onChildAdded.listen((e) => _updateTransformer(e))..onChildChanged.listen((e) => _updateTransformer(e));
  }

  Future<void> updateName(String name) => _fbDb.reference().child('users/${_fbUtil.currentUser.uid}/name').set(name);
  Future<void> updateNick(String nick) => _fbDb.reference().child('users/${_fbUtil.currentUser.uid}/nick').set(nick);

  Future<String> uploadProfilePic([File f]) async {
    f ??= await FilePicker.getFile();
    final StorageReference ref = _fbStor.ref().child('profilepics').child(_fbUtil.currentUser.uid).child('profilepic.jpeg');
    if (f == null) {
      return null;
    }
    final StorageUploadTask uploadTask = ref.putFile(
      f,
      StorageMetadata(contentType: 'image/jpeg'),
    );
    await uploadTask.onComplete;
    await Future.delayed(Duration(seconds: 4));
    if (uploadTask.isSuccessful) {
      String newUrl = await _fbStor.ref().child('profilepics').child(_fbUtil.currentUser.uid).child('profilepic_256x256.jpeg').getDownloadURL();
      _fbDb.reference().child('users/${_fbUtil.currentUser.uid}/last_propic_edit').set(DateTime.now().millisecondsSinceEpoch);
      return newUrl;
    } else {
      return null;
    }
  }

  Future<String> _getProfilePic([String uid]) async {
    uid ??= _fbUtil.currentUser?.uid;
    if (uid == null) {
      return null;
    }
    try {
      return await _fbStor.ref().child('profilepics').child(uid).child('profilepic_256x256.jpeg').getDownloadURL();
    } catch (e) {
      dev.log('PROFILEPIC_NOT_FOUND');
      return null;
    }
  }

  Future<void> _updateTransformer(Event e) async {
    users[e.snapshot.key] = e.snapshot.value;
    users[e.snapshot.key]['profile_pic_url'] = await _getProfilePic(e.snapshot.key);
    users[e.snapshot.key]['uid'] = e.snapshot.key;
    if (!sortedUids.contains(e.snapshot.key)) {
      sortedUids.add(e.snapshot.key);
      sortedUids.sort((p1, p2) => users[p2]['score'] - users[p1]['score']);
    }
    _userController.sink.add(users);
  }
}
