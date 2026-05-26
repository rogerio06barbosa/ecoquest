import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:email_validator/email_validator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/register/password_requirements_view.dart';
import '../widgets/register/confirm_password_requirements_view.dart';
import '../widgets/register/email_requirements_view.dart';
import '../models/user_model.dart';

class RegisterScreen extends StatefulWidget {
  final FirebaseAuth auth;

  RegisterScreen({super.key, FirebaseAuth? auth})
      : auth = auth ?? FirebaseAuth.instance;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final phoneController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  String? emailValidator(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    if (!EmailValidator.validate(value)) return 'Invalid email format';
    return null;
  }

  bool isEmailValid(String? value) {
    if (emailValidator(value) == null) return true;
    return false;
  }

  String? requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  String? phoneValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final phoneRegex = RegExp(r'^[0-9+\-\s()]+$');
    if (!phoneRegex.hasMatch(value)) return 'Invalid phone number';
    return null;
  }

  bool isPasswordValid(String password) {
    return password.length >= 8 &&
        RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password) &&
        RegExp(r'[0-9]').hasMatch(password) &&
        RegExp(r'[^A-Za-z0-9]').hasMatch(password);
  }

  bool passwordMatch(String password, String confirmPassword) {
    return password == confirmPassword;
  }

  bool passwordMatch_() {
    return passwordMatch(
        passwordController.text, confirmPasswordController.text);
  }

  String? confirmPasswordValidator(String? value) {
    if (value == null || value.isEmpty) return 'This field is required';
    if (value != passwordController.text) return 'The passwords do not match';
    return null;
  }

  Future<void> register() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final credential = await widget.auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (credential.user == null) throw Exception("User creation failed");

      final userModel = UserModel(
        uid: credential.user!.uid,
        firstName: firstNameController.text.trim(),
        lastName: lastNameController.text.trim(),
        email: emailController.text.trim(),
        phoneNumber: phoneController.text.trim(),
      );

      await Future.wait([
        credential.user!
            .updateDisplayName('${userModel.firstName} ${userModel.lastName}'),
        FirebaseFirestore.instance
            .collection('users')
            .doc(userModel.uid)
            .set(userModel.toMap()),
        credential.user!.reload(),
      ]);

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/dashboard');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String message = 'Error: ${e.message ?? e.code}';
      if (e.code == 'email-already-in-use') {
        message = 'This email is already in use';
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Unexpected error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputDecoration inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/login');
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Create an account',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const Key('register_first_name'),
                        controller: firstNameController,
                        decoration: inputDecoration('First name'),
                        validator: (value) =>
                            requiredValidator(value, 'First name'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        key: const Key('register_last_name'),
                        controller: lastNameController,
                        decoration: inputDecoration('Last name'),
                        validator: (value) =>
                            requiredValidator(value, 'Last name'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('register_email'),
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: inputDecoration('Email'),
                  validator: emailValidator,
                  onChanged: (_) => setState(() {}),
                ),
                EmailRequirementsView(
                  email: emailController.text,
                  valid: isEmailValid(emailController.text),
                ),
                TextFormField(
                  key: const Key('register_phone'),
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: inputDecoration('Phone number (optional)'),
                  validator: phoneValidator,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('register_password'),
                  controller: passwordController,
                  obscureText: _obscurePassword,
                  decoration: inputDecoration('Password').copyWith(
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(_obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (value) => !isPasswordValid(value ?? '')
                      ? "Password does not meet requirements"
                      : null,
                ),
                PasswordRequirementsView(
                  password: passwordController.text,
                  valid: isPasswordValid(passwordController.text),
                  match: passwordMatch_(),
                ),
                TextFormField(
                  key: const Key('register_confirm_password'),
                  controller: confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  decoration: inputDecoration('Repeat password').copyWith(
                    suffixIcon: IconButton(
                      onPressed: () => setState(() =>
                          _obscureConfirmPassword = !_obscureConfirmPassword),
                      icon: Icon(_obscureConfirmPassword
                          ? Icons.visibility_off
                          : Icons.visibility),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: confirmPasswordValidator,
                ),
                ConfirmPasswordView(
                  password: passwordController.text,
                  confirmPassword: confirmPasswordController.text,
                  valid: isPasswordValid(passwordController.text),
                  match: passwordMatch_(),
                ),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    key: const Key('register_submit'),
                    onPressed: _isLoading ? null : register,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Create account'),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already have an account?'),
                    TextButton(
                      onPressed: () =>
                          Navigator.pushReplacementNamed(context, '/login'),
                      child: const Text('Sign in'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
