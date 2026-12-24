import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../grid/index.dart';
import 'person_badge.dart';

class StandingPersonToken extends StatelessWidget {
  const StandingPersonToken({
    super.key,
    required this.person,
    required this.cellSizePixels,
  });

  final Person person;

  final double cellSizePixels;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: cellSizePixels,
    child: Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        Positioned(
          bottom: cellSizePixels * 0.25,
          child: StandingSkinPicture(
            skin: person.skin,
            heightPixels: cellSizePixels * 1.8,
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: PersonBadge(person: person, sizePixels: cellSizePixels * 0.4),
        ),
      ],
    ),
  );
}
