import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  FirebaseUtil _fbUtil = FirebaseUtil.getInstance();
  MediaQueryData _mqData = MediaQueryData();
  TextEditingController _tecName = TextEditingController();
  TextEditingController _tecNick = TextEditingController();
  GlobalKey<FormState> _fState = GlobalKey<FormState>();

  bool _uploading = false;
  bool _updatingName = false;
  bool _updatingNick = false;

  String _initialName;
  String _initialNick;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _fbUtil.users.initComplete;
      _initialName = _fbUtil.users.users.singleWhere(
              (u) => u['uid'] == _fbUtil.currentUser.uid)['name'] ??
          'default';
      _initialNick = _fbUtil.users.users.singleWhere(
              (u) => u['uid'] == _fbUtil.currentUser.uid)['nick'] ??
          'def';
      _tecName.text = _initialName;
      _tecNick.text = _initialNick;
    });
  }

  @override
  void dispose() {
    super.dispose();
    _tecName.dispose();
    _tecNick.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        setState(() {
          _updatingName = _tecName.text != _initialName;
          _updatingNick = _tecNick.text != _initialNick;
        });
        if (_updatingName) {
          await _fbUtil.users.updateName(_tecName.text);
        }
        if (_updatingNick) {
          await _fbUtil.users.updateNick(_tecNick.text);
        }
        return true;
      },
      child: Scaffold(
          appBar: AppBar(
            title: Text('Profilo'),
            leading: IconButton(
                icon: Icon(Icons.arrow_back),
                onPressed: () async {
                  setState(() {
                    _updatingName = _tecName.text != _initialName;
                    _updatingNick = _tecNick.text != _initialNick;
                  });
                  if (_updatingName) {
                    await _fbUtil.users.updateName(_tecName.text);
                  }
                  if (_updatingNick) {
                    await _fbUtil.users.updateNick(_tecNick.text);
                  }
                  Navigator.pop(context);
                }),
            actions: <Widget>[
              IconButton(
                icon: Icon(Icons.settings),
                onPressed: null,
              )
            ],
          ),
          body: FutureBuilder(
              future: Future.wait(
                  [_fbUtil.storage.initComplete, _fbUtil.users.initComplete]),
              builder: (context, initSn) => initSn.hasData
                  ? ListView(
                      padding: EdgeInsets.all(15),
                      children: <Widget>[
                        MediaQuery(
                          data: _mqData,
                          child: Container(
                            height: 272,
                            padding: EdgeInsets.all(8),
                            alignment: Alignment.center,
                            child: Stack(children: <Widget>[
                              Center(
                                child: StreamBuilder(
                                    stream: _fbUtil.storage.onPicEdit,
                                    initialData: _fbUtil.storage.myPicUrl,
                                    builder: (context, snapshot) {
                                      if (_uploading) {
                                        return Center(
                                          child: CircularProgressIndicator(),
                                        );
                                      } else if (snapshot.hasData) {
                                        return ClipOval(
                                          child: CachedNetworkImage(
                                              imageUrl: snapshot.data,
                                              height: 256,
                                              width: 256,
                                              useOldImageOnUrlChange: true,
                                              placeholder: (context, url) =>
                                                  Container(
                                                    alignment: Alignment.center,
                                                    decoration: BoxDecoration(
                                                        shape: BoxShape.circle),
                                                    child:
                                                        CircularProgressIndicator(),
                                                  )),
                                        );
                                      } else {
                                        return Container(
                                          color: Colors.grey,
                                        );
                                      }
                                    }),
                              ),
                              Positioned(
                                  top: 200,
                                  left: MediaQuery.of(context).size.width * 0.6,
                                  child: Container(
                                    height: 38,
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.grey.shade300),
                                    child: IconButton(
                                        icon: Icon(
                                          Icons.edit,
                                          size: 22,
                                          color: Colors.grey.shade700,
                                        ),
                                        onPressed: _uploading
                                            ? null
                                            : () {
                                                Future f = _fbUtil.storage
                                                    .uploadProfilePic();
                                                setState(() {
                                                  _uploading = true;
                                                });
                                                f.then((_) {
                                                  setState(() {
                                                    _uploading = false;
                                                  });
                                                });
                                              }),
                                  )),
                            ]),
                          ),
                        ),
                        Container(
                          height: 20,
                        ),
                        Form(
                          key: _fState,
                          child: Column(
                            children: <Widget>[
                              TextFormField(
                                enabled: !_updatingName,
                                textInputAction: TextInputAction.done,
                                onEditingComplete: () {
                                  setState(() {
                                    _updatingName = true;
                                  });
                                  _fbUtil.users
                                      .updateName(_tecName.text)
                                      .then((_) => setState(() {
                                            _updatingName = false;
                                          }));
                                },
                                controller: _tecName,
                                decoration: InputDecoration(
                                    suffix: _updatingName
                                        ? CircularProgressIndicator()
                                        : null,
                                    labelText: 'Nome',
                                    focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            width: 1.5,
                                            color: Colors.lightBlue),
                                        gapPadding: 3,
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                    errorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        gapPadding: 3,
                                        borderSide: BorderSide(
                                            color: Colors.red, width: 1.5)),
                                    enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            width: 1.5, color: Colors.grey),
                                        gapPadding: 3,
                                        borderRadius:
                                            BorderRadius.circular(12))),
                                autocorrect: false,
                              ),
                              Container(
                                height: 15,
                              ),
                              TextFormField(
                                enabled: !_updatingNick,
                                textInputAction: TextInputAction.done,
                                onEditingComplete: () {
                                  if (_fState.currentState.validate()) {
                                    setState(() {
                                      _updatingNick = true;
                                    });
                                    _fbUtil.users
                                        .updateNick(_tecNick.text)
                                        .then((_) => setState(() {
                                              _updatingNick = false;
                                            }));
                                  }
                                },
                                controller: _tecNick,
                                decoration: InputDecoration(
                                    suffix: _updatingNick
                                        ? CircularProgressIndicator()
                                        : null,
                                    labelText: 'Soprannome',
                                    focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            width: 1.5,
                                            color: Colors.lightBlue),
                                        gapPadding: 3,
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                    errorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        gapPadding: 3,
                                        borderSide: BorderSide(
                                            color: Colors.red, width: 1.5)),
                                    enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            width: 1.5, color: Colors.grey),
                                        gapPadding: 3,
                                        borderRadius:
                                            BorderRadius.circular(12))),
                                validator: (text) => text.length > 5
                                    ? 'Massimo 5 caratteri'
                                    : null,
                                autocorrect: false,
                              ),
                            ],
                          ),
                        )
                      ],
                    )
                  : Center(child: CircularProgressIndicator()))),
    );
  }
}
