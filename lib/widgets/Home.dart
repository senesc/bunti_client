import 'package:bunti_client/util/FirebaseSingleton.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

enum AuthStatus {
  NOT_DETERMINED,
  NOT_LOGGED_IN,
  LOGGED_IN,
}

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirebaseUtil _fbUtil = FirebaseUtil.getInstance();

  @override
  Widget build(BuildContext context) {
    return Container(child: showActions());
  }

  Widget showActions() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            Column(
              children: <Widget>[
                OutlineButton(
                  child: Text("Log out"),
                  onPressed: () => _fbUtil.signOut(),
                ),
                OutlineButton(
                    onPressed: () async {
                      await _fbUtil.getProfilePic();
                      setState(() {});
                    },
                    child: Text("Download img")),
                OutlineButton(
                  onPressed: () async {
                    await _fbUtil.uploadProfilePic();
                    setState(() {});
                  },
                  child: Text("Upload img - impiega tipo 7 sec"),
                ),
              ],
            ),
            _fbUtil.downloadUrl == null
                ? Container()
                : Image.network(_fbUtil.downloadUrl),
            Column(
              children: <Widget>[
                Text('Cose di debug - non toccare pls'),
                OutlineButton(
                    onPressed: () async {
                      _fbUtil.createPrize();
                    },
                    child: Text("Create prize")),
              ],
            )
          ],
        ),
      );
}
