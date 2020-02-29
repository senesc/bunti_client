import 'package:bunti_client/util/PreferencesSingleton.dart';
import 'package:flutter/material.dart';

class UpdateDialog extends StatefulWidget {
  const UpdateDialog({this.onValueChange, this.initialValue, this.newVersion});

  final bool initialValue;
  final void Function(bool) onValueChange;
  final String newVersion;

  @override
  State createState() => new UpdateDialogState();
}

class UpdateDialogState extends State<UpdateDialog> {
  bool _dontShowAgain;

  @override
  void initState() {
    super.initState();
    _dontShowAgain = widget.initialValue;
    String newVersion = widget.newVersion;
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
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(13, 20, 13, 7),
              child: Text(
                'Apri App Distribution per aggiornare alla versione ${widget.newVersion}',
                style: TextStyle(fontSize: 16),
              ),
            ),
            Row(
              children: <Widget>[
                Checkbox(
                    value: _dontShowAgain,
                    onChanged: (v) {
                      setState(() {
                        _dontShowAgain = v;
                      });
                      widget.onValueChange(v);
                    }),
                Text('Non mostrare più')
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                FlatButton(
                    child: Text('Apri App Distribution'),
                    onPressed: null), //TODO launch appdistribution with intent
                FlatButton(
                    child: Text('OK'),
                    onPressed: () {
                      PreferencesUtil.getInstance
                          .setDontShowAgain(_dontShowAgain);
                      Navigator.pop(context);
                    }),
              ],
            )
          ]),
        ));
  }
}
