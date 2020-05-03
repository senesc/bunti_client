import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class ManDialog extends StatelessWidget {
  ManDialog({this.keyword}) {
    _fTxt = FirebaseDatabase.instance.reference().child('man/$keyword').once();
  }

  final String keyword;
  Future<DataSnapshot> _fTxt;

  @override
  Widget build(BuildContext context) {
    return Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.0)),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 15, 8, 15),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(
              "Manuale",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            FutureBuilder<DataSnapshot>(
                future: _fTxt,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    return Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        snapshot.data.value,
                        style: TextStyle(fontSize: 15),
                      ),
                    );
                  } else {
                    return Container(
                      alignment: Alignment.center,
                      child: const CircularProgressIndicator(),
                      height: 200,
                    );
                  }
                }),
            Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                FlatButton(child: Text('OK'), onPressed: () => Navigator.pop(context)),
              ],
            )
          ]),
        ));
  }
}
