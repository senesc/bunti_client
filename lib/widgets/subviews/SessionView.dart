import 'dart:async';
import 'dart:developer' as dev;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';

import '../../util/MyColors.dart';

class SessionView extends StatefulWidget {
  final String sid;

  SessionView(this.sid);

  @override
  _SessionViewState createState() => _SessionViewState();
}

class _SessionViewState extends State<SessionView> {
  final FirebaseUtil _fbUtil = FirebaseUtil.getInstance();
  Map _session;
  StreamSubscription _sub;
  final double marginAndPadding = 18;
  final double tileHeight = 56;

  final TextStyle _tableStyle = TextStyle(fontSize: 16);

  @override
  void initState() {
    _session = _fbUtil.sessions.sessions[widget.sid];
    _sub = _fbUtil.sessions.onSessionChange.listen((newSess) {
      if (newSess[widget.sid] != _session) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          setState(() {});
        });
        _session = newSess[widget.sid];
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Sessione',
        ),
        automaticallyImplyLeading: true,
        backgroundColor: MyColors.mainScreenColors[2],
      ),
      body: Column(
          children: List<Widget>()
            ..add(AnimatedContainer(
              duration: Duration(milliseconds: 200),
              curve: Curves.ease,
              color: Colors.grey.shade300,
              height: _canApprove(_session) ? 50 : 0,
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              child: Row(
                children: <Widget>[
                  Expanded(
                      child: FlatButton.icon(
                    onPressed: () => _fbUtil.sessions.setApproval(widget.sid, true),
                    icon: Icon(Icons.done, color: Colors.white),
                    label: Text('Approva', style: TextStyle(color: Colors.white)),
                    color: Colors.green,
                  )),
                  Container(
                    width: 12,
                  ),
                  Expanded(
                      child: FlatButton.icon(
                    onPressed: () => _fbUtil.sessions.setApproval(widget.sid, false),
                    icon: Icon(Icons.remove_circle, color: Colors.white),
                    label: Text('Rifiuta', style: TextStyle(color: Colors.white)),
                    color: Colors.red,
                  ))
                ],
              ),
            ))
            ..add(Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: <Widget>[_buildInfoTable(), _buildDetailCard()],
              ),
            ))),
    );
  }

  String _getProposedDateFromTs(int ts) {
    ts ??= 0;
    DateTime time = DateTime.fromMillisecondsSinceEpoch(ts);
    DateTime confrontDay = DateTime.now();
    if (time.year == confrontDay.year && time.month == confrontDay.month && time.day == confrontDay.day) {
      return 'Sessione di oggi alle ${time.hour}:${time.minute}';
    }
    confrontDay.subtract(Duration(days: 1));
    if (time.year == confrontDay.year && time.month == confrontDay.month && time.day == confrontDay.day) {
      return 'Sessione di ieri alle ${time.hour}:${time.minute}';
    }
    return 'Sessione del ${time.day.toString().padLeft(2, '0')}/${time.month.toString().padLeft(2, '0')}/${time.year} alle ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildInfoTable() {
    return Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
            padding: const EdgeInsets.all(12),
            child: Table(columnWidths: {
              0: FlexColumnWidth(1),
              1: FlexColumnWidth(2)
            }, children: [
              TableRow(
                children: [
                  Text(
                    'Stato',
                    style: _tableStyle,
                  ),
                  Text(_getSessionText(_session), style: _tableStyle)
                ],
              ),
            ])));
  }

  Widget _buildDetailCard() {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Wrap(
          //TODO add protection from saving empty session, and remove not enabled on server when pushed and on client when disabling too
          children: _session['session']?.keys?.map<Widget>((k) => _buildAvatar(k))?.toList(),
        ),
      ),
    );
  }

  //TODO add a lot of consts

  Widget _buildAvatar(String uid) {
    return Builder(
      builder: (context) => Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            ClipOval(
              child: InkWell(
                onTap: () => _showUserDetailSheet(context, uid),
                child: CachedNetworkImage(
                  imageUrl: _fbUtil.users.users[uid]['profile_pic_url'] ?? '',
                  height: 64,
                  width: 64,
                  useOldImageOnUrlChange: true,
                  placeholder: (context, url) => IconButton(icon: Icon(Icons.account_circle), onPressed: null),
                ),
              ),
            ),
            Text(_fbUtil.users.users[uid]['name'])
          ],
        ),
      ),
    );
  }

  void _showUserDetailSheet(BuildContext context, String uid) {
    List<Widget> prizeList = _buildUserPrizeList(uid);
    Scaffold.of(context).showBottomSheet(
        (context) => LayoutBuilder(builder: (context, constraints) {
              Map<String, double> fractionSizes = _getSheetSizes(context, constraints, prizeList);
              return DraggableScrollableSheet(
                expand: true,
                builder: (context, controller) => SingleChildScrollView(
                  controller: controller,
                  physics: prizeList.length < 4 ? NeverScrollableScrollPhysics() : null,
                  padding: EdgeInsets.all(8),
                  //controller: controller,
                  child: Container(
                    height: prizeList.length > 4 ? prizeList.length * tileHeight : 5 * tileHeight,
                    margin: const EdgeInsets.only(top: 10, left: 15, right: 15),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.all(Radius.circular(12)), boxShadow: [BoxShadow(blurRadius: 10, color: Colors.grey[300], spreadRadius: 3)]),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: prizeList,
                    ),
                  ),
                ),
                initialChildSize: fractionSizes['initial'],
                minChildSize: fractionSizes['min'],
                maxChildSize: fractionSizes['max'],
              );
            }),
        backgroundColor: Colors.transparent);
  }

  Map<String, double> _getSheetSizes(BuildContext context, BoxConstraints constraints, List children) {
    Map<String, double> sizes = Map<String, double>();
    double init = (marginAndPadding + 5 * tileHeight) / constraints.maxHeight;
    sizes['initial'] = init;
    double max = (marginAndPadding + children.length * tileHeight) / constraints.maxHeight;
    sizes['max'] = max < init ? init : max;
    double min = children.length > 4 ? (marginAndPadding + 5 * tileHeight) / constraints.maxHeight : (marginAndPadding + children.length * tileHeight) / constraints.maxHeight;
    sizes['min'] = min;
    return sizes;
  }

  List<Widget> _buildUserPrizeList(String uid) {
    List<Widget> list = List<Widget>();
    _session['session'][uid].forEach((k, v) {
      if (_fbUtil.prizes.prizes[k] == null || (_fbUtil.prizes.prizes[k]['type'] == 'counter' && v != 0)) {
        //TODO remove debug
        list.add(ListTile(
          title: Text((_fbUtil.prizes.prizes[k] ?? Map())['name'] ?? 'err'),
          leading: Icon(Icons.toys),
          trailing: Text(v.toString() ?? 'err'),
        ));
      }
    });
    return list;
  }

  bool _canApprove(Map session) {
    if (session['status'] == 'approved' || (session['approval']?.containsKey(_fbUtil.currentUser.uid) ?? false && session['session'][_fbUtil.currentUser.uid]['enabled'] ?? false)) {
      return false;
    } else {
      return true;
    }
    //TODO update other similar method in approvalcard.
  }

  String _getSessionText(Map session) {
    if (session['status'] == 'pending') {
      return 'In attesa di approvazione';
    } else if (session['status'] == 'approved') {
      int ts = session['confirmed_ts'];
      if (ts != null) {
        DateTime time = DateTime.fromMillisecondsSinceEpoch(ts);
        DateTime confrontDay = DateTime.now();
        if (time.year == confrontDay.year && time.month == confrontDay.month && time.day == confrontDay.day) {
          return 'Approvata oggi alle ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}'; //TODO update .toString().padLeft(2, '0') in other similar
        }
        confrontDay.subtract(Duration(days: 1));
        if (time.year == confrontDay.year && time.month == confrontDay.month && time.day == confrontDay.day) {
          return 'Approvata ieri alle ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
        }
        return 'Approvata il ${time.day.toString().padLeft(2, '0')}/${time.month.toString().padLeft(2, '0')}/${time.year} alle ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
      } else {
        return 'err: appr missing ts';
      }
    }
    return 'err: unkn status';
  }
}
