import 'dart:async';
import 'dart:developer' as dev;

import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:flutter/material.dart';

class EditPrizeList extends StatefulWidget {
  @override
  _EditPrizeListState createState() => _EditPrizeListState();
}

class _EditPrizeListState extends State<EditPrizeList> {
  TextEditingController _tecName = TextEditingController();
  TextEditingController _tecPt = TextEditingController(text: "0");
  TextEditingController _tecCat = TextEditingController(text: "default");
  bool _showFab = true;
  bool _showLPI = false;
  GlobalKey<FormState> _fKey = GlobalKey<FormState>();
  FirebaseUtil _fbUtil = FirebaseUtil.getInstance();
  StreamSubscription _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = _fbUtil.prizes.onPrizeChange.listen((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          _showLPI = false;
        });
      });
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text("Gestisci premi"),
        bottom: _showLPI
            ? PreferredSize(
                child: LinearProgressIndicator(),
                preferredSize: Size.fromHeight(6))
            : null,
      ),
      floatingActionButton: _showFab
          ? Builder(
              builder: (context) => FloatingActionButton(
                    child: Icon(Icons.person_add),
                    onPressed: () {
                      setState(() {
                        _showFab = false;
                      });
                      _addPrizeBottomSheet(context);
                    },
                  ))
          : null,
      body: StreamBuilder<Map<dynamic, dynamic>>(
        stream: _fbUtil.prizes.onPrizeChange,
        initialData: _fbUtil.prizes.prizes,
        builder: (context, prizeSn) {
          return ListView(
            children: List<Widget>.generate(prizeSn.data.length, (i) {
              return ListTile(
                title: Text(prizeSn.data.values.elementAt(i)['name'] ?? 'err'),
                subtitle:
                    Text(prizeSn.data.values.elementAt(i)['category'] ?? 'err'),
                leading: Text(
                    prizeSn.data.values.elementAt(i)['value'].toString() ??
                        'err'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    IconButton(
                        icon: Icon(Icons.edit),
                        onPressed: () {
                          renamePrizeBottomSheet(context, i);
                        }),
                    IconButton(
                        icon: Icon(Icons.delete),
                        onPressed: () {
                          setState(() {
                            _showLPI = true;
                          });
                          _fbUtil.prizes.deletePrize({
                            'id': prizeSn.data.keys.elementAt(i)
                          }).then((_) => setState(() {
                                _showLPI = false;
                              }));
                        })
                  ],
                ),
              );
            }),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    _tecName.dispose();
    _tecPt.dispose();
    _tecCat.dispose();
  }

  void _addPrizeBottomSheet(BuildContext context) {
    _tecName.clear();
    _tecPt.text = "0";
    _tecCat.text = 'default';
    Scaffold.of(context)
        .showBottomSheet(
          (context) => Container(
              margin: const EdgeInsets.only(
                  top: 5, left: 15, right: 15, bottom: 15),
              height: 350,
              padding: EdgeInsets.all(15.0),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(Radius.circular(15)),
                  boxShadow: [
                    BoxShadow(
                        blurRadius: 10,
                        color: Colors.grey[300],
                        spreadRadius: 5)
                  ]),
              child: Form(
                key: _fKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    Text(
                      "Inserisci un nuovo premio",
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 22),
                    ),
                    TextFormField(
                      autofocus: true,
                      keyboardType: TextInputType.text,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          gapPadding: 0,
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                        ),
                        icon: Icon(Icons.edit),
                        labelText: 'Nome',
                      ),
                      controller: _tecName,
                      validator: (txt) =>
                          txt.isEmpty ? "Devi inserire un nome" : null,
                    ),
                    TextFormField(
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          gapPadding: 0,
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                        ),
                        icon: Icon(Icons.settings_backup_restore),
                        labelText: 'Punti',
                      ),
                      controller: _tecPt,
                      validator: (txt) {
                        if (RegExp(r"^(\-?)([0-9]+)$").hasMatch(txt)) {
                          return null;
                        }
                        return "Inserisci un numero positivo o negativo senza spazi";
                      },
                    ),
                    TextFormField(
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          gapPadding: 0,
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                        ),
                        icon: Icon(Icons.category),
                        labelText: 'Categoria',
                      ),
                      controller: _tecCat,
                    ),
                    OutlineButton.icon(
                      icon: Icon(Icons.add),
                      label: Text('Aggiungi'),
                      onPressed: () {
                        if (_fKey.currentState.validate()) {
                          setState(() {
                            _showLPI = true;
                          });
                          _fbUtil.prizes.createPrize({
                            'name': _tecName.text,
                            'value': int.parse(_tecPt.text),
                            'category': _tecCat.text
                          }).then((_) {
                            setState(() {
                              _showLPI = false;
                            });
                          });
                          Navigator.pop(context);
                        }
                      },
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(8))),
                    ),
                  ],
                ),
              )),
        )
        .closed
        .then((_) {
      setState(() {
        _showFab = true;
      });
    });
  }

  /*Widget buildDialog(int i) => AlertDialog(
        title: Text("Vuoi eliminare ${_d.usersData[i]['name']}?"),
        content: Text(
            "Se elimini un giocatore non sarai più in grado di recuperare i suoi dati"),
        actions: <Widget>[
          FlatButton(
            child: Text("No"),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          FlatButton(
            child: Text("Sì"),
            onPressed: () {
              setState(() {
                _d.removeUser(_d.usersData[i]['id']);
              });
              Navigator.pop(context);
            },
          )
        ],
      );*/

  void renamePrizeBottomSheet(BuildContext context, int i) {
    //dev.log(_fbUtil.prizes.prizes.values.elementAt(i).toString());
    _tecName.text = _fbUtil.prizes.prizes.values.elementAt(i)['name'];
    _tecPt.text = _fbUtil.prizes.prizes.values.elementAt(i)['value'].toString();
    _tecCat.text = _fbUtil.prizes.prizes.values.elementAt(i)['category'];
    setState(() {
      _showFab = false;
    });
    Scaffold.of(context)
        .showBottomSheet(
          (context) => Container(
            margin:
                const EdgeInsets.only(top: 5, left: 15, right: 15, bottom: 15),
            height: 350,
            padding: EdgeInsets.all(15.0),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(15)),
                boxShadow: [
                  BoxShadow(
                      blurRadius: 10, color: Colors.grey[300], spreadRadius: 5)
                ]),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: <Widget>[
                Text(
                  "Modifica premio",
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 22),
                ),
                TextFormField(
                  autofocus: true,
                  keyboardType: TextInputType.text,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      gapPadding: 0,
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                    icon: Icon(Icons.edit),
                    labelText: 'Nome',
                  ),
                  controller: _tecName,
                  validator: (txt) =>
                      txt.isEmpty ? "Devi inserire un nome" : null,
                ),
                TextFormField(
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      gapPadding: 0,
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                    icon: Icon(Icons.settings_backup_restore),
                    labelText: 'Punti',
                  ),
                  controller: _tecPt,
                  validator: (txt) {
                    if (RegExp(r"^(\-?)([0-9]+)$").hasMatch(txt)) {
                      return null;
                    }
                    return "Inserisci un numero positivo o negativo senza spazi";
                  },
                ),
                TextFormField(
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      gapPadding: 0,
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                    icon: Icon(Icons.category),
                    labelText: 'Categoria',
                  ),
                  controller: _tecCat,
                ),
                OutlineButton.icon(
                  icon: Icon(Icons.edit),
                  label: Text('Rinomina'),
                  onPressed: () {
                    if (_tecName.text.isNotEmpty) {
                      _fbUtil.prizes.updatePrize({
                        _fbUtil.prizes.prizes.keys.elementAt(i): {
                          'name': _tecName.text,
                          'value': int.parse(_tecPt.text),
                          'category': _tecCat.text
                        }
                      });
                      setState(() {
                        _showLPI = true;
                      });
                      Navigator.pop(context);
                    }
                  },
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(8))),
                ),
              ],
            ),
          ),
        )
        .closed
        .then((_) {
      setState(() {
        _showFab = true;
      });
    });
  }
}
