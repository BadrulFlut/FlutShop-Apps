import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';

import '../../../providers/auth_provider.dart';
import '../../../theme/app_colors.dart';
import '../../widgets/custom_text_field_widget.dart';

class RegisterWidget extends StatefulWidget {
  final VoidCallback? onRegisterSuccess;

  const RegisterWidget({super.key, this.onRegisterSuccess});

  @override
  State<RegisterWidget> createState() => _RegisterWidgetState();
}

class _RegisterWidgetState extends State<RegisterWidget> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _ageController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final success = await authProvider.register(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      name: _nameController.text.trim(),
      age: int.tryParse(_ageController.text.trim()) ?? 0,
      phone: int.tryParse(_phoneController.text.trim()) ?? 0,
      isActive: true,
    );

    if (!mounted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registrasi berhasil! Silakan login.'),
            backgroundColor: AppColors.success,
          ),
        );
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onRegisterSuccess?.call();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.errorMessage ?? 'Registrasi gagal'),
            backgroundColor: AppColors.lightError,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomTextInputWidget(
            controller: _nameController,
            hintText: 'Enter name',
            maxLines: 1,
            titleTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.fontPrimary,
              fontWeight: FontWeight.w500,
            ),
            titleText: 'Name',
            isRequired: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Name is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          CustomTextInputWidget(
            controller: _emailController,
            hintText: 'Enter email',
            maxLines: 1,
            keyboardType: TextInputType.emailAddress,
            titleTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.fontPrimary,
              fontWeight: FontWeight.w500,
            ),
            titleText: 'Email',
            isRequired: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Email is required';
              }
              if (!value.contains('@')) {
                return 'Invalid email format';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          CustomTextInputWidget(
            controller: _ageController,
            hintText: 'Enter age',
            maxLines: 1,
            keyboardType: TextInputType.number,
            titleTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.fontPrimary,
              fontWeight: FontWeight.w500,
            ),
            titleText: 'Age',
            isRequired: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Age is required';
              }
              final age = int.tryParse(value);
              if (age == null || age <= 0) {
                return 'Invalid age';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          CustomTextInputWidget(
            controller: _phoneController,
            hintText: 'Enter phone number',
            maxLines: 1,
            keyboardType: TextInputType.phone,
            titleTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.fontPrimary,
              fontWeight: FontWeight.w500,
            ),
            titleText: 'Phone',
            isRequired: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Phone is required';
              }
              final phone = int.tryParse(value);
              if (phone == null || phone <= 0) {
                return 'Invalid phone number';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          CustomTextInputWidget(
            controller: _passwordController,
            hintText: 'Enter password',
            maxLines: 1,
            obscureText: true,
            titleTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.fontPrimary,
              fontWeight: FontWeight.w500,
            ),
            titleText: 'Password',
            isRequired: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Password is required';
              }
              if (value.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          Selector<AuthProvider, bool>(
            selector: (context, provider) => provider.isLoading,
            builder: (context, isLoading, child) {
              return Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _handleRegister,
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: AppColors.lightPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.lightOnPrimary,
                                ),
                              ),
                            )
                          : Text(
                              'Register',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.lightOnPrimary),
                            ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
