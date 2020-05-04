import '../../../util/firebase/FirebaseSingleton.dart';
import '../../subviews/SessionView.dart';
import 'package:flutter/material.dart';
import 'dart:developer' as dev;

class SessionCard extends StatefulWidget {
  @override
  _SessionCardState createState() => _SessionCardState();
}

class _SessionCardState extends State<SessionCard> {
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
                    children: List<Widget>.generate(sessionSn.data.length < 10 ? sessionSn.data.length : 10, (sI) {
                      Map session = sessionSn.data[_fbUtil.sessions.sortedSids[sI]];
                      return ListTile(
                        leading: _getLeadingIcon(session['status']),
                        title: Text(_getDateFromTs(session['proposed_timestamp']) ?? 'err_missing_ts'),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => SessionView(session['sid']))),
                      );
                    })
                      ..insert(
                          0,
                          AppBar(
                            backgroundColor: Colors.green[600],
                            automaticallyImplyLeading: false,
                            centerTitle: true,
                            elevation: 0,
                            leading: _isLoading ? CircularProgressIndicator() : null,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12))),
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
    if (time.year == confrontDay.year && time.month == confrontDay.month && time.day == confrontDay.day) {
      return 'Oggi alle ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }
    confrontDay.subtract(Duration(days: 1));
    if (time.year == confrontDay.year && time.month == confrontDay.month && time.day == confrontDay.day) {
      return 'Ieri alle ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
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
}
