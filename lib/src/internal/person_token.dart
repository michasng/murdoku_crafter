import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../grid/skin_picture.dart';
import 'person_badge.dart';

class PersonToken extends StatelessWidget {
  const PersonToken({
    super.key,
    required this.person,
    required this.cellSizePixels,
  });

  final Person person;

  final double cellSizePixels;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      SkinPicture(skin: person.skin, sizePixels: cellSizePixels * 0.8),
      Positioned(
        right: 0,
        bottom: 0,
        child: PersonBadge(person: person, sizePixels: cellSizePixels * 0.4),
      ),
    ],
  );
}
