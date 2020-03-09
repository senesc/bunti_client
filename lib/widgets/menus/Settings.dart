import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:bunti_client/widgets/menus/EditPrizes.dart';
import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  final FirebaseUtil _fbUtil = FirebaseUtil.getInstance();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Impostazioni'),
      ),
      body: ListView(
        children: <Widget>[
          FutureBuilder(
              future: _fbUtil.enableEditPrizes,
              builder: (context, snapshot) {
                if (snapshot.data ?? false) {
                  return ListTile(
                    title: Text('[Debug] Modifica Premi'),
                    leading: Icon(Icons.developer_mode),
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => EditPrizeList())),
                  );
                } else {
                  return Container();
                }
              })
        ],
      ),
    );
  }
}
