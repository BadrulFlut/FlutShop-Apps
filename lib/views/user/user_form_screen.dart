import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../models/user_model.dart';
import '../../providers/user_provider.dart';
import '../../theme/app_colors.dart';
import '../widgets/custom_appbar_widget.dart';
import '../widgets/custom_text_field_widget.dart';

class UserFormScreen extends StatefulWidget {
  final UserModel? user;
  final String? userId;

  const UserFormScreen({super.key, this.user, this.userId});

  static const String routeName = '/user-form';

  bool get isEditMode => user != null || userId != null;

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode) {
      if (widget.user != null) {
        _loadUserData(widget.user!);
      } else if (widget.userId != null && widget.userId!.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _fetchUser();
        });
      }
    }
  }

  Future<void> _fetchUser() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    await userProvider.getUserById(widget.userId!);
    if (userProvider.userDetail != null && mounted) {
      setState(() {
        _loadUserData(userProvider.userDetail!);
      });
    }
  }

  void _loadUserData(UserModel user) {
    _nameController.text = user.name;
    _phoneController.text = user.phone.toString();
    _emailController.text = user.email;
    _isActive = user.isActive;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);

    String phoneString = _phoneController.text.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    while (phoneString.isNotEmpty && phoneString.startsWith('0')) {
      phoneString = phoneString.substring(1);
    }

    if (phoneString.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nomor telepon tidak valid')),
      );
      return;
    }

    final phone = int.tryParse(phoneString);

    if (phone == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nomor telepon tidak valid')),
      );
      return;
    }

    if (widget.isEditMode) {
      final userId = widget.user?.id ?? widget.userId;
      if (userId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('ID user tidak ditemukan')),
          );
        }
        return;
      }

      await userProvider.updateUser(
        id: userId,
        name: _nameController.text.trim(),
        phone: phone,
        email: _emailController.text.trim(),
        isActive: _isActive,
      );

      if (userProvider.errorMessage == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User berhasil diperbarui')),
        );
        context.pop(true);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              userProvider.errorMessage ?? 'Gagal memperbarui user',
            ),
          ),
        );
      }
    } else {
      // TODO: Implement create user if needed
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fitur create user belum tersedia')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: CustomAppBarWidget(
        title: Text(
          widget.isEditMode ? 'Edit User' : 'Tambah User',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.fontPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        foregroundColor: AppColors.fontPrimary,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 4),
            color: AppColors.lightSecondary,
          ),
        ),
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.isEditMode ? 'Edit User' : 'Tambah User',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: AppColors.fontPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.isEditMode
                              ? 'Perbarui detail user untuk memperbarui management user.'
                              : 'Masukkan detail user untuk menambahkannya ke management user.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.fontSecondary),
                        ),
                        const SizedBox(height: 24),
                        CustomTextInputWidget(
                          titleText: 'Nama User',
                          isRequired: true,
                          controller: _nameController,
                          hintText: 'Masukan nama user',
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Nama user wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        CustomTextInputWidget(
                          titleText: 'No Telephone',
                          isRequired: true,
                          controller: _phoneController,
                          hintText: 'Masukan nomor telepon',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Nomor telepon wajib diisi';
                            }
                            final phoneString = value.replaceAll(
                              RegExp(r'[^0-9]'),
                              '',
                            );
                            if (phoneString.isEmpty) {
                              return 'Nomor telepon tidak valid';
                            }
                            if (phoneString.startsWith('0')) {
                              return 'Nomor telepon tidak boleh diawali dengan 0';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        CustomTextInputWidget(
                          titleText: 'Email',
                          isRequired: true,
                          controller: _emailController,
                          hintText: 'Masukan email',
                          keyboardType: TextInputType.emailAddress,
                          enabled: !widget.isEditMode,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Email wajib diisi';
                            }
                            final emailRegex = RegExp(
                              r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                            );
                            if (!emailRegex.hasMatch(value.trim())) {
                              return 'Format email tidak valid';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildStatusSection(),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  border: Border(
                    top: BorderSide(color: AppColors.borderPrimary, width: 1),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: _ButtonConfirmation(
                          onTap: () => context.pop(),
                          color: AppColors.backgroundPrimary,
                          border: Border.all(color: AppColors.borderPrimary),
                          child: Text(
                            'Batal',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.fontPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ButtonConfirmation(
                          onTap: userProvider.isLoading ? null : _handleSubmit,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (userProvider.isLoading)
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              else ...[
                                Text(
                                  widget.isEditMode ? 'Simpan' : 'Tambah',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  PhosphorIconsBold.check,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatusSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.backgroundPrimary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderPrimary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Status User',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            'Jika user telah lama tidak aktif anda bisa menonaktifkan status user secara manual.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.fontSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                _isActive ? 'Aktif' : 'Nonaktif',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.fontPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 12),
              Switch(
                value: _isActive,
                activeColor: AppColors.primaryBase,
                inactiveThumbColor: AppColors.fontSecondary,
                inactiveTrackColor: AppColors.borderPrimary,
                onChanged: (value) {
                  setState(() {
                    _isActive = value;
                  });
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ButtonConfirmation extends StatelessWidget {
  final VoidCallback? onTap;
  final Widget child;
  final Color? color;
  final Border? border;
  final double borderRadius;
  const _ButtonConfirmation({
    required this.onTap,
    required this.child,
    this.color = AppColors.primaryBase,
    this.border,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(borderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            border: border,
          ),
          child: child,
        ),
      ),
    );
  }
}
