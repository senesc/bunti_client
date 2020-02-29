import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

enum AuthStatus {
  NOT_DETERMINED,
  NOT_LOGGED_IN,
  LOGGED_IN,
}

class DebugActionsPage extends StatefulWidget {
  @override
  _DebugActionsPageState createState() => _DebugActionsPageState();
}

class _DebugActionsPageState extends State<DebugActionsPage> {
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
                      await _fbUtil.storage.getProfilePic();
                      setState(() {});
                    },
                    child: Text("Download img")),
                OutlineButton(
                  onPressed: () async {
                    await _fbUtil.storage.uploadProfilePic();
                    setState(() {});
                  },
                  child: Text("Upload img - impiega tipo 7 sec"),
                ),
              ],
            ),
            FutureBuilder(
              future: _fbUtil.storage.myPicUrl,
              builder: (context, snapshot) =>
                  snapshot.hasData ? Image.network(snapshot.data) : Container(),
            ),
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
