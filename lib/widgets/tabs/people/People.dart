import 'package:bunti_client/widgets/tabs/people/ApprovalCard.dart';
import 'package:bunti_client/widgets/tabs/people/PeopleCard.dart';
import 'package:flutter/material.dart';

class PeoplePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(12),
      children: <Widget>[PeopleCard(), Container(height: 20), ApprovalCard()],
    );
  }
}
