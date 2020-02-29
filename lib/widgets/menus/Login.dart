import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final FirebaseUtil _fbUtil = FirebaseUtil.getInstance();
  final TextEditingController _tecEm = TextEditingController();
  final TextEditingController _tecPw = TextEditingController();
  final GlobalKey<FormState> _fState = GlobalKey<FormState>();

  @override
  void dispose() {
    super.dispose();
    _tecEm.dispose();
    _tecPw.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<FirebaseUser>(
      stream: _fbUtil.multiAuthStateChanged,
      initialData: null,
      builder: (context, snapshot) {
        if (snapshot.data != null) {
          Navigator.pop(context, snapshot.data.uid != null);
          return SafeArea(
              child: Container(
            color: Colors.white,
            child: Center(
              child: CircularProgressIndicator(),
            ),
          ));
          ;
        } else {
          return Scaffold(
              body: SafeArea(
            child: Container(
              alignment: Alignment.center,
              padding: EdgeInsets.all(12.0),
              child: Form(
                key: _fState,
                child: Column(children: [
                  Text(
                      'La mail deve essere valida e la password deve avere almeno 6 caratteri'),
                  TextFormField(
                    keyboardType: TextInputType.emailAddress,
                    controller: _tecEm,
                  ),
                  TextFormField(
                    obscureText: true,
                    controller: _tecPw,
                    validator: (text) => text.length > 5
                        ? null
                        : 'La password deve contenere almeno 6 caratteri',
                  ),
                  OutlineButton.icon(
                      onPressed: () {
                        if (_fState.currentState.validate()) {
                          _fbUtil.signIn(_tecEm.text, _tecPw.text);
                        }
                      },
                      icon: Icon(Icons.chevron_right),
                      label: Text("Log in")),
                  OutlineButton.icon(
                      onPressed: () {
                        if (_fState.currentState.validate()) {
                          _fbUtil.signUp(_tecEm.text, _tecPw.text);
                        }
                      },
                      icon: Icon(Icons.add_box),
                      label: Text("Registrati"))
                ]),
              ),
            ),
          ));
        }
      },
    );
  }
}
