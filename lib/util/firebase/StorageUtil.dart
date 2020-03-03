import 'dart:async';
import 'dart:developer' as dev;
import 'dart:io';

import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

class StorageUtil {
  final FirebaseUtil _fbUtil;
  final FirebaseStorage _fbStor = FirebaseStorage.instance;
  Future<bool> initComplete;

  String myPicUrl;
  StreamController<String> _picEditController = StreamController<String>();
  Stream<String> onPicEdit;

  StorageUtil(this._fbUtil) {
    initComplete = Future(() async {
      await _fbUtil.initComplete;
      onPicEdit = _picEditController.stream.asBroadcastStream();
      if (_fbUtil.currentUser != null) {
        myPicUrl = await getProfilePic();
        dev.log(myPicUrl ?? 'null 1');
        _picEditController.sink.add(myPicUrl);
        return true;
      }
      _fbUtil.onAuthStateChanged.listen((u) async {
        if (u != null) {
          myPicUrl = await getProfilePic();
          dev.log(myPicUrl ?? 'null 2');
          _picEditController.sink.add(myPicUrl);
          return true;
        }
        myPicUrl = null;
        return false;
      });
      myPicUrl = null;
      return false;
    });
  }

  Future<String> uploadProfilePic([File f]) async {
    f ??= await FilePicker.getFile();
    final StorageReference ref = _fbStor
        .ref()
        .child('profilepics')
        .child(_fbUtil.currentUser.uid)
        .child('profilepic.jpeg');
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
      String newUrl = await _fbStor
          .ref()
          .child('profilepics')
          .child(_fbUtil.currentUser.uid)
          .child('profilepic_256x256.jpeg')
          .getDownloadURL();
      _picEditController.sink.add(newUrl);
      return newUrl;
    } else {
      return null;
    }
  }

  Future<String> getProfilePic([String uid]) async {
    uid ??= _fbUtil.currentUser?.uid;
    if (uid == null) {
      return null;
    }
    try {
      return await _fbStor
          .ref()
          .child('profilepics')
          .child(uid)
          .child('profilepic_256x256.jpeg')
          .getDownloadURL();
    } catch (e) {
      dev.log('PROFILEPIC_NOT_FOUND');
      return null;
    }
  }
}
