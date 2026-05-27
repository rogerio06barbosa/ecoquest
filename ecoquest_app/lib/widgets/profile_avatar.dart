import 'dart:convert'; 
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProfileAvatar extends StatelessWidget {
  final String imageUrl;
  final double radius;
  final bool showEditIcon;
  final VoidCallback? onTap;

  const ProfileAvatar({
    Key? key,
    required this.imageUrl,
    this.radius = 60,
    this.showEditIcon = false,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ImageProvider? imageProvider;

    if (imageUrl.isNotEmpty) {
      if (imageUrl.startsWith('http')) {
        imageProvider = CachedNetworkImageProvider(imageUrl);
      } else {
        imageProvider = MemoryImage(base64Decode(imageUrl));
      }
    }

    Widget avatar = CircleAvatar(
      radius: radius,
      backgroundColor: Colors.grey.shade300,
      backgroundImage: imageProvider,
      child: imageUrl.isEmpty
          ? Icon(Icons.person, size: radius, color: Colors.white)
          : null,
    );

    if (showEditIcon) {
      avatar = Stack(
        alignment: Alignment.bottomRight,
        children: [
          avatar,
          const CircleAvatar(
            radius: 18,
            backgroundColor: Colors.blue,
            child: Icon(Icons.camera_alt, color: Colors.white, size: 20),
          ),
        ],
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: avatar,
    );
  }
}