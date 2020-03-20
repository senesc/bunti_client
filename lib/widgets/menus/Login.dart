import 'dart:developer' as dev;

import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final FirebaseUtil _fbUtil = FirebaseUtil.getInstance();
  final TextEditingController _tecEm = TextEditingController();
  final TextEditingController _tecPw = TextEditingController();
  final GlobalKey<FormState> _fState = GlobalKey<FormState>();
  final FocusNode _node = FocusNode();

  bool _invalidEmail = false;
  bool _takenEmail = false;
  bool _wrongPassword = false;
  bool _loggingIn = false;
  bool _weakPassword = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fbUtil.onAuthStateChanged.listen((u) {
        if (u != null) {
          Phoenix.rebirth(context);
        }
      });
    });
  }

  @override
  void dispose() {
    super.dispose();
    _tecEm.dispose();
    _tecPw.dispose();
    _node.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () {
        SystemChannels.platform.invokeMethod('SystemNavigator.pop');
        return Future.value(false);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Login/Registrati'),
          automaticallyImplyLeading: false,
        ),
        body: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.all(18.0),
          child: Form(
            key: _fState,
            child: SingleChildScrollView(
              child:
                  Column(mainAxisAlignment: MainAxisAlignment.start, children: [
                Container(
                  height: 5,
                ),
                Text('Inserisci la tua email e la tua password per accedere'),
                Container(height: 15),
                TextFormField(
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  onEditingComplete: () {
                    _node.requestFocus();
                  },
                  controller: _tecEm,
                  decoration: InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.alternate_email),
                      focusedBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(width: 1.5, color: Colors.lightBlue),
                          gapPadding: 3,
                          borderRadius: BorderRadius.circular(12)),
                      errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          gapPadding: 3,
                          borderSide:
                              BorderSide(color: Colors.red, width: 1.5)),
                      enabledBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(width: 1.5, color: Colors.grey),
                          gapPadding: 3,
                          borderRadius: BorderRadius.circular(12))),
                  validator: (text) {
                    String msg = _invalidEmail
                        ? 'Utente non registrato'
                        : !RegExp(r'^([a-zA-Z0-9_\-\.]+)@([a-zA-Z0-9_\-\.]+)\.([a-zA-Z]{2,5})$')
                                .hasMatch(text)
                            ? 'Inserisci una mail valida'
                            : _takenEmail ? 'Utente già registrato' : null;
                    _invalidEmail = false;
                    _takenEmail = false;
                    setState(() {
                      _loggingIn = false;
                    });
                    return msg;
                  },
                  autocorrect: false,
                ),
                Container(height: 20),
                TextFormField(
                  focusNode: _node,
                  obscureText: true,
                  controller: _tecPw,
                  decoration: InputDecoration(
                      prefixIcon: Icon(Icons.vpn_key),
                      labelText: 'Password',
                      focusedBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(width: 1.5, color: Colors.lightBlue),
                          gapPadding: 3,
                          borderRadius: BorderRadius.circular(12)),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        gapPadding: 3,
                        borderSide:
                            BorderSide(color: Colors.redAccent, width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(width: 1.5, color: Colors.grey),
                          gapPadding: 3,
                          borderRadius: BorderRadius.circular(12))),
                  validator: (text) {
                    String msg = _wrongPassword
                        ? 'Password errata'
                        : text.length < 6
                            ? 'La password deve contenere almeno 6 caratteri'
                            : _weakPassword
                                ? 'La password è troppo debole'
                                : null;
                    _wrongPassword = false;
                    _weakPassword = false;
                    setState(() {
                      _loggingIn = false;
                    });
                    return msg;
                  },
                ),
                Container(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: <Widget>[
                    OutlineButton.icon(
                        onPressed: () {
                          if (_fState.currentState.validate()) {
                            setState(() {
                              _loggingIn = true;
                            });
                            Future<void> f =
                                _fbUtil.signIn(_tecEm.text, _tecPw.text);
                            f.catchError((e, trace) {
                              switch (e) {
                                case 'ERROR_WRONG_PASSWORD':
                                  _wrongPassword = true;
                                  _fState.currentState.validate();
                                  break;
                                case 'ERROR_USER_NOT_FOUND':
                                  _invalidEmail = true;
                                  _fState.currentState.validate();
                              }
                            });
                          }
                        },
                        icon: Icon(Icons.done),
                        label: Text("Log in")),
                    OutlineButton.icon(
                        onPressed: () {
                          setState(() {
                            _loggingIn = true;
                          });
                          if (_fState.currentState.validate()) {
                            Future<void> f =
                                _fbUtil.signUp(_tecEm.text, _tecPw.text);
                            f.catchError((e) {
                              switch (e) {
                                case 'ERROR_EMAIL_ALREADY_IN_USE':
                                  dev.log('em used');
                                  _takenEmail = true;
                                  _fState.currentState.validate();
                                  break;
                                case 'ERROR_WEAK_PASSWORD':
                                  _weakPassword = true;
                                  _fState.currentState.validate();
                                  break;
                              }
                            });
                          }
                        },
                        icon: Icon(Icons.add),
                        label: Text("Sign up"))
                  ],
                ),
                _loggingIn ? CircularProgressIndicator() : Container(),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
