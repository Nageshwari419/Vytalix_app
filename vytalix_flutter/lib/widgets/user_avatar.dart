import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import '../providers/auth_provider.dart';

class UserAvatar extends StatelessWidget {
  final double radius;
  final double iconSize;

  const UserAvatar({
    super.key, 
    this.radius = 16,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final size = radius * 2;
    
    return ClipOval(
      child: (user?.profilePhoto != null && user!.profilePhoto!.isNotEmpty)
        ? Image.memory(
            base64Decode(user!.profilePhoto!),
            fit: BoxFit.cover,
            width: size,
            height: size,
            errorBuilder: (context, error, stackTrace) => Container(
              width: size,
              height: size,
              color: Colors.blueGrey,
              child: Icon(Icons.person, color: Colors.white, size: iconSize),
            ),
          )
        : Container(
            color: Colors.blueGrey,
            width: size,
            height: size,
            child: Icon(Icons.person, color: Colors.white, size: iconSize),
          ),
    );
  }
}
