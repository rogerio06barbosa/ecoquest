import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../models/user_model.dart';
import '../widgets/profile_view.dart';
import '../widgets/profile_edit_form.dart';
import '../widgets/points_badge.dart'; 
import '../models/user_model.dart'; 

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({Key? key}) : super(key: key);

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;
  
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _bioController = TextEditingController();

  UserModel? _currentUser;
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  // Firebase Logic
  Future<void> _fetchUserData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      final doc = await _firestore.collection('users').doc(user.uid).get();
      
      if (doc.exists && doc.data() != null) {
        setState(() {
          _currentUser = UserModel.fromFirestore(doc.data()!, doc.id);
          _firstNameController.text = _currentUser!.firstName;
          _lastNameController.text = _currentUser!.lastName;
          _bioController.text = _currentUser!.bio;
          _isLoading = false;
        });
      }
    } catch (e) {
      _showSnackBar("Error loading profile: $e", isError: true);
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final updatedData = {
        'firstName': _firstNameController.text.trim(),
        'lastName': _lastNameController.text.trim(),
        'bio': _bioController.text.trim(),
      };

      await _firestore.collection('users').doc(_currentUser!.uid).update(updatedData);

      setState(() {
        _currentUser = _currentUser!.copyWith(
          firstName: updatedData['firstName'],
          lastName: updatedData['lastName'],
          bio: updatedData['bio'],
        );
        _isEditing = false;
        _isSaving = false;
      });

      _showSnackBar("Profile updated successfully!");
    } catch (e) {
      setState(() => _isSaving = false);
      _showSnackBar("Error saving profile: $e", isError: true);
    }
  }

  Future<void> _updateProfilePicture() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);

    if (pickedFile == null) return;

    setState(() => _isSaving = true);

    try {
      final file = File(pickedFile.path);
      final ref = _storage.ref().child('profile_pictures/${_currentUser!.uid}');
      
      await ref.putFile(file);
      final downloadUrl = await ref.getDownloadURL();

      await _firestore.collection('users').doc(_currentUser!.uid).update({
        'profileImageUrl': downloadUrl,
      });

      setState(() {
        _currentUser = _currentUser!.copyWith(profileImageUrl: downloadUrl);
        _isSaving = false;
      });

      _showSnackBar("Avatar updated successfully!");
    } catch (e) {
      setState(() => _isSaving = false);
      _showSnackBar("Error updating avatar: $e", isError: true);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  void _cancelEditing() {
    _firstNameController.text = _currentUser!.firstName;
    _lastNameController.text = _currentUser!.lastName;
    _bioController.text = _currentUser!.bio;
    setState(() => _isEditing = false);
  }

  // User Interface
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_currentUser == null) {
      return const Scaffold(
        body: Center(child: Text("No data found.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Profile' : 'My Profile'),
        actions: [
          if (!_isEditing)
            Center(
              child: PointsBadge(points: _currentUser!.points),
            ),
          const SizedBox(width: 30),
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => _auth.signOut(), 
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: _isEditing 
            ? ProfileEditForm(
                formKey: _formKey,
                firstNameController: _firstNameController,
                lastNameController: _lastNameController,
                bioController: _bioController,
                currentUser: _currentUser!,
                isSaving: _isSaving,
                onSave: _saveProfile,
                onCancel: _cancelEditing,
                onUpdatePicture: _updateProfilePicture,
              )
            : ProfileView(
                currentUser: _currentUser!,
                onEditPressed: () => setState(() => _isEditing = true),
              ),
      ),
    );
  }
}