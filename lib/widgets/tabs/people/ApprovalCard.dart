import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:flutter/material.dart';
import 'dart:developer' as dev;

class ApprovalCard extends StatefulWidget {
  @override
  _ApprovalCardState createState() => _ApprovalCardState();
}

class _ApprovalCardState extends State<ApprovalCard> {
  final FirebaseUtil _fbUtil = FirebaseUtil.getInstance();

  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, Map<dynamic, dynamic>>>(
        stream: _fbUtil.sessions.onSessionChange,
        initialData: _fbUtil.sessions.sessions,
        builder: (context, sessionSn) {
          if (sessionSn.data.length > 0) {
            return Container(
              child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: List<Widget>.generate(
                        sessionSn.data.length < 10 ? sessionSn.data.length : 10,
                        (i) => ListTile(
                              leading: _getLeadingIcon(
                                  sessionSn.data.values.elementAt(i)['status']),
                              title: Text(_getDateFromTs(sessionSn.data.values
                                      .elementAt(i)['proposed_timestamp']) ??
                                  'err_missing_ts'),
                              trailing: _getShowBtns(sessionSn.data.values
                                      .elementAt(i)['approval'])
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                          InkWell(
                                              child: Container(
                                                height: 34,
                                                width: 64,
                                                decoration: BoxDecoration(
                                                    color: Colors.green,
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                5))),
                                                child: Icon(
                                                  Icons.done,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              onTap: () async {
                                                setState(() {
                                                  _isLoading = true;
                                                });
                                                await _fbUtil.sessions
                                                    .setApproval(
                                                        sessionSn.data.keys
                                                            .elementAt(i),
                                                        true);
                                                setState(() {
                                                  _isLoading = false;
                                                });
                                              }),
                                          Container(
                                            width: 5,
                                          ),
                                          InkWell(
                                            child: Container(
                                              height: 34,
                                              width: 64,
                                              decoration: BoxDecoration(
                                                  color: Colors.red,
                                                  borderRadius:
                                                      BorderRadius.all(
                                                          Radius.circular(5))),
                                              child: Icon(
                                                Icons.cancel,
                                                color: Colors.white,
                                              ),
                                            ),
                                            onTap: () async {
                                              setState(() {
                                                _isLoading = true;
                                              });
                                              await _fbUtil.sessions
                                                  .setApproval(
                                                      sessionSn.data.keys
                                                          .elementAt(i),
                                                      false);
                                              setState(() {
                                                _isLoading = false;
                                              });
                                            },
                                          )
                                        ])
                                  : null,
                            ))
                      ..insert(
                          0,
                          AppBar(
                            backgroundColor: Colors.blue[800],
                            automaticallyImplyLeading: false,
                            centerTitle: true,
                            elevation: 0,
                            leading:
                                _isLoading ? CircularProgressIndicator() : null,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(12),
                                    topRight: Radius.circular(12))),
                            title: Text('Sessioni'),
                          )),
                  )),
            );
          } else {
            return Container();
          }
        });
  }

  String _getDateFromTs(int ts) {
    ts ??= 0;
    DateTime time = DateTime.fromMillisecondsSinceEpoch(ts);
    DateTime confrontDay = DateTime.now();
    if (time.year == confrontDay.year &&
        time.month == confrontDay.month &&
        time.day == confrontDay.day) {
      return 'Oggi alle ${time.hour}:${time.minute}';
    }
    confrontDay.subtract(Duration(days: 1));
    if (time.year == confrontDay.year &&
        time.month == confrontDay.month &&
        time.day == confrontDay.day) {
      return 'Ieri alle ${time.hour}:${time.minute}';
    }
    return '${time.day.toString().padLeft(2, '0')}/${time.month.toString().padLeft(2, '0')}/${time.year} alle ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Icon _getLeadingIcon(String status) {
    switch (status) {
      case 'pending':
        return Icon(
          Icons.error_outline,
          color: Colors.yellow.shade700,
        );
        break;
      case 'approved':
        return Icon(
          Icons.check_circle_outline,
          color: Colors.green.shade600,
        );
        break;
      default:
        return Icon(Icons.device_unknown);
        break;
    }
  }

  bool _getShowBtns(Map approval) {
    return !(approval?.containsKey(_fbUtil.currentUser.uid) ?? false);
  }
}
