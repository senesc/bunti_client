import '../util/firebase/FirebaseSingleton.dart';
import '../widgets/ConfirmDialog.dart';
import '../widgets/menus/Settings.dart';
import 'package:flutter/material.dart';

class MyDrawer extends StatelessWidget {
  final FirebaseUtil _fbUtil = FirebaseUtil.getInstance();

  @override
  Widget build(BuildContext context) {
    return Drawer(
        child: SafeArea(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          ListTile(
            title: Text('Reset sessione'),
            leading: Icon(Icons.settings_backup_restore),
            onTap: () {
              showDialog(
                  context: context,
                  builder: (context) => ConfirmDialog(
                        title: "Sei sicuro?",
                        description: "Una volta resettata, la sessione non è recuperabile.",
                      )).then((v) => v ? _fbUtil.sessions.resetServerSession() : null);
            },
          ),
          Divider(),
          ListTile(
            title: Text('Impostazioni'),
            leading: Icon(Icons.settings),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => SettingsPage())),
          ),
          ListTile(
            title: Text('Log out'),
            leading: Icon(Icons.exit_to_app),
            onTap: () => _fbUtil.signOut(),
          )
        ],
      ),
    ));
  }
}
