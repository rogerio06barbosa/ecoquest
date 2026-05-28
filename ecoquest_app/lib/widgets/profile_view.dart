import 'package:flutter/material.dart';
import '../models/user_model.dart';
import 'profile_avatar.dart';

class ProfileView extends StatelessWidget {
  final UserModel currentUser;
  final VoidCallback onEditPressed;

  const ProfileView({
    super.key,
    required this.currentUser,
    required this.onEditPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ProfileAvatar(imageUrl: currentUser.profileImageUrl),
        const SizedBox(height: 16),
        Text(
          '${currentUser.firstName} ${currentUser.lastName}'.trim(),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text(
          currentUser.email,
          style: const TextStyle(fontSize: 16, color: Colors.grey),
        ),
        const SizedBox(height: 32),
        Align(
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Bio",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 8),
              Text(
                currentUser.bio.isNotEmpty
                    ? currentUser.bio
                    : "Hi! I'm an EcoQuest User.",
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onEditPressed,
            child: const Text('Edit Profile'),
          ),
        ),
      ],
    );
  }
}
