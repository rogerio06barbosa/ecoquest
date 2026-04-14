
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:email_validator/email_validator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

  dynamic emailValidator(dynamic email) => !(email.isNotEmpty && EmailValidator.validate(email)) ? 'Email is required' : null;

  String? requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  bool passwordValidator(dynamic password) {
    return passwordErrors(password).isEmpty;
  }

  String? phoneValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // opcional
    }

    final phone = value.trim();

    // only accepts digits, spaces, +, -, ()
    final phoneRegex = RegExp(r'^[0-9+\-\s()]+$');

    if (!phoneRegex.hasMatch(phone)) {
      return 'Invalid phone number';
    }

    return null;
  }


  List<String> passwordErrors(String password) {
    List<String> errors = [];

    if (password.isEmpty) errors.add("Required");
    if (password.length < 8) errors.add("Needs 8 characters");
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      errors.add("Missing an uppercase letter");
    }
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      errors.add("Missing a lowercase letter");
    }
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      errors.add("Missing a number");
    }
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
      errors.add("Missing a special character");
    }

    return errors;
  }

  String? confirmPasswordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'This field is required';
    }

    if (value != passwordController.text) {
      return 'The passwords do not match';
    }

    return null;
  }

  Future<void> register() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final credential = await widget.auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final firstName = firstNameController.text.trim();
      final lastName = lastNameController.text.trim();
      final fullName = '$firstName $lastName'.trim();

      await credential.user?.updateDisplayName(fullName);
      await credential.user?.reload();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(credential.user!.uid)
          .set({
        'uid': credential.user!.uid,
        'first_name': firstName,
        'last_name': lastName,
        'email': emailController.text.trim(),
        'phone_number': phoneController.text.trim(),
        // 'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      Navigator.pushReplacementNamed(context, '/dashboard');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message;

      switch (e.code) {
        case 'email-already-in-use':
          message = 'This email is already on our database';
          break;
        case 'invalid-email':
          message = 'Invalid email';
          break;
        case 'weak-password':
          message = 'The password is too weak';
          break;
        default:
          message = 'Error: ${e.message ?? e.code}';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro inesperado: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  InputDecoration inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    );
  }

  Widget buildPasswordRule(String text, bool satisfied) {
    return Row(
      children: [
        Icon(
          satisfied ? Icons.check_circle : Icons.cancel,
          size: 16,
          color: satisfied ? Colors.green : Colors.red,
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: satisfied ? Colors.green : Colors.red,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentPassword = passwordController.text;

    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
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
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Fill the form bellow to register',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: firstNameController,
                        textInputAction: TextInputAction.next,
                        decoration: inputDecoration('First name'),
                        validator: (value) => requiredValidator(value, 'First name'),
                        key: const Key('register_first_name'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: lastNameController,
                        textInputAction: TextInputAction.next,
                        decoration: inputDecoration('Last name'),
                        validator: (value) => requiredValidator(value, 'Last name'),
                        key: const Key('register_last_name'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: inputDecoration('Email'),
                  validator: (value) => emailValidator(value),
                  key: const Key('register_email'),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: inputDecoration('Phone number (optional)'),
                  validator: phoneValidator,
                  key: const Key('register_phone'),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: passwordController,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.next,
                  decoration: inputDecoration('Password').copyWith(
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                  ),
                  validator: (value) => !passwordValidator(value) ? "Password is required" : null,
                  onChanged: (_) {
                    setState(() {});
                  },
                  key: const Key('register_password'),
                ),

                const SizedBox(height: 8),
                if (currentPassword.isNotEmpty && !passwordValidator(currentPassword)) ...{
                  buildPasswordRule(
                    'Needs 8 characters',
                    currentPassword.length >= 8,
                  ),
                  const SizedBox(height: 4),
                  buildPasswordRule(
                    'Needs an uppercase letter',
                    RegExp(r'[A-Z]').hasMatch(currentPassword),
                  ),
                  const SizedBox(height: 4),
                  buildPasswordRule(
                    'Needs a lowercase letter',
                    RegExp(r'[a-z]').hasMatch(currentPassword),
                  ),
                  const SizedBox(height: 4),
                  buildPasswordRule(
                    'Needs a number',
                    RegExp(r'[0-9]').hasMatch(currentPassword),
                  ),
                  const SizedBox(height: 4),
                  buildPasswordRule(
                    r'Needs a special character',
                    RegExp(r'[^A-Za-z0-9]').hasMatch(currentPassword),
                  ),
                },

                const SizedBox(height: 16),

                TextFormField(
                  controller: confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  textInputAction: TextInputAction.done,
                  decoration: inputDecoration('Repeat password').copyWith(
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscureConfirmPassword =
                              !_obscureConfirmPassword;
                        });
                      },
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                  ),
                  validator: confirmPasswordValidator,
                  key: const Key('register_confirm_password'),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : register,
                    key: const Key('register_submit'),
                    child: _isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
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
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/login');
                      },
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