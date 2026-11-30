import 'package:flutter/material.dart';
import '../../domain/models/user_model.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.user,
    this.radius = 22,
    this.showStatusDot = true,
  });

  final StudentUser user;
  final double radius;
  final bool showStatusDot;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: radius * 2,
          height: radius * 2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                user.avatarColor.withValues(alpha: 0.85),
                user.avatarColor,
              ],
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            user.initials,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: radius * 0.72,
              letterSpacing: -0.2,
            ),
          ),
        ),
        if (showStatusDot)
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: radius * 0.56,
              height: radius * 0.56,
              decoration: BoxDecoration(
                color: user.status.color,
                shape: BoxShape.circle,
                border: Border.all(color: surface, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}
