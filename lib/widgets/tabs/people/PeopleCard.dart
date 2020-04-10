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
        borderRadius: BorderRadius.circular(12),
      ),
      child: StreamBuilder<Map<dynamic, dynamic>>(
          stream: _fbUtil.users.onUserChange,
          initialData: _fbUtil.users.users,
          builder: (context, userSn) {
            if (userSn.data.length > 0) {
              return Container(
                child: Column(
                  children:
                      List<Widget>.generate(userSn.data.values.length, (i) {
                    return ListTile(
                      leading:
                          userSn.data.values.elementAt(i)['profile_pic_url'] ==
                                  null
                              ? Icon(Icons.account_circle)
                              : ClipOval(
                                  child: CachedNetworkImage(
                                  width: 48,
                                  height: 48,
                                  imageUrl: userSn.data.values
                                      .elementAt(i)['profile_pic_url'],
                                )),
                      title: Text(
                          userSn.data.values.elementAt(i)['name'] ?? 'err'),
                      trailing: Text(
                          userSn.data.values.elementAt(i)['score'].toString() ??
                              'err'),
                      subtitle: Text(
                          userSn.data.values.elementAt(i)['nick'] ?? 'defau'),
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
