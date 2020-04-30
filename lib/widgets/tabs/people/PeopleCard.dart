import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class PeopleCard extends StatefulWidget {
  @override
  _PeopleCardState createState() => _PeopleCardState();
}

class _PeopleCardState extends State<PeopleCard> {
  final FirebaseUtil _fbUtil = FirebaseUtil.getInstance();

  @override
  Widget build(BuildContext context) => Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: StreamBuilder<Map<dynamic, dynamic>>(
          stream: _fbUtil.users.onUserChange,
          initialData: _fbUtil.users.users,
          builder: (context, userSn) {
            if (userSn.data.length > 0) {
              return Container(
                child: Column(
                  children: List<Widget>.generate(userSn.data.values.length, (uI) {
                    Map<dynamic, dynamic> user = userSn.data[_fbUtil.users.sortedUids[uI]];
                    return ListTile(
                      leading: user['profile_pic_url'] == null
                          ? Icon(Icons.account_circle)
                          : ClipOval(
                              child: CachedNetworkImage(
                              width: 48,
                              height: 48,
                              imageUrl: user['profile_pic_url'],
                            )),
                      title: Text("${user['onfire'] ? '🔥 ' : ''}${user['name'] ?? 'err'}"),
                      trailing: Container(
                        width: 64,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              user['score'].toString() ?? 'err',
                              style: TextStyle(color: Colors.blueAccent, fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              user['ranked_score'].toString() ?? 'err',
                              style: TextStyle(color: Colors.blueAccent, fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      subtitle: Text(user['nick'] ?? 'defau'),
                    );
                  }),
                ),
              );
            } else {
              return Container(
                  height: 250,
                  child: Expanded(
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ));
            }
          }));
}
