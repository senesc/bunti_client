import 'package:flutter/material.dart';

class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({this.title, this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.0)),
        child: Container(
          padding: EdgeInsets.fromLTRB(8, 20, 8, 15),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(
              title,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(13, 20, 13, 7),
              child: Text(
                description,
                style: TextStyle(fontSize: 16),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                FlatButton(
                    child: Text('SÌ'),
                    onPressed: () => Navigator.pop(context,
                        true)), //TODO launch appdistribution with intent
                FlatButton(
                    child: Text('NO'),
                    onPressed: () => Navigator.pop(context, false)),
              ],
            )
          ]),
        ));
  }
}
