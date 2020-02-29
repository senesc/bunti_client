import 'package:bunti_client/util/PreferencesSingleton.dart';
import 'package:flutter/material.dart';

class UpdateDialog extends StatefulWidget {
  const UpdateDialog({this.onValueChange, this.initialValue});

  final bool initialValue;
  final void Function(bool) onValueChange;

  @override
  State createState() => new UpdateDialogState();
}

class UpdateDialogState extends State<UpdateDialog> {
  bool _dontShowAgain;

  @override
  void initState() {
    super.initState();
    _dontShowAgain = widget.initialValue;
  }

  Widget build(BuildContext context) {
    return Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.0)),
        child: Container(
          padding: EdgeInsets.fromLTRB(8, 20, 8, 15),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(
              'È disponibile un aggiornamento',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            CheckboxListTile(
                title: Text('Non mostrare più'),
                value: _dontShowAgain,
                onChanged: (v) {
                  setState(() {
                    _dontShowAgain = v;
                  });
                  widget.onValueChange(v);
                }),
            Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Spacer(),
                FlatButton(
                    child: Text('Apri App Distribution'),
                    onPressed: null), //TODO launch appdistribution with intent
                Spacer(),
                FlatButton(
                    child: Text('OK'),
                    onPressed: () {
                      PreferencesUtil.getInstance
                          .setDontShowAgain(_dontShowAgain);
                      Navigator.pop(context);
                    }),
                Spacer()
              ],
            )
          ]),
        ));
  }
}
