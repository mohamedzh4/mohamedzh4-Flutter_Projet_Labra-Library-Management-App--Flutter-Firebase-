import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../data/models/user_model.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  String? _selectedAvatar;
  bool _initialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _syncUser(UserModel? user) {
    if (_initialized || user == null) return;

    _nameController.text = user.name;
    _emailController.text = user.email;
    _selectedAvatar = user.photoUrl;
    _initialized = true;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    await ref.read(authControllerProvider.notifier).updateProfile(
          name: _nameController.text.trim(),
          photoUrl: _selectedAvatar,
        );

    if (mounted) {
      final error = ref.read(authControllerProvider).error;
      if (error != null) {
        context.showSnackBar(error.toString(), isError: true);
      } else {
        context.showSnackBar('Profile updated!');
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final user = ref.watch(currentUserProvider).valueOrNull;
    _syncUser(user);

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    _AvatarPreview(
                      avatarUrl: _selectedAvatar,
                      name: user.name,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final selected = await _pickAvatar(context);
                        if (selected != null && mounted) {
                          setState(() => _selectedAvatar = selected);
                        }
                      },
                      icon: const Icon(Icons.image_outlined),
                      label: const Text('Choose Avatar'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              AppTextField(
                label: 'Full Name',
                controller: _nameController,
                validator: Validators.name,
                prefixIcon: const Icon(Icons.person_outline),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Email',
                controller: _emailController,
                readOnly: true,
                prefixIcon: const Icon(Icons.email_outlined),
              ),
              const SizedBox(height: 32),
              AppButton(
                text: 'Save Changes',
                onPressed: _save,
                isLoading: authState.isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<String?> _pickAvatar(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Choose an Avatar', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: List.generate(3, (index) {
                  final assetPath = 'assets/avatars/avatar_${index + 1}.svg';
                  return GestureDetector(
                    onTap: () => Navigator.pop(context, assetPath),
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.transparent,
                      child: ClipOval(
                        child: SvgPicture.asset(assetPath, width: 80, height: 80),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarPreview extends StatelessWidget {
  final String? avatarUrl;
  final String name;

  const _AvatarPreview({
    required this.avatarUrl,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 54,
      backgroundColor: context.colors.primary.withValues(alpha: 0.12),
      child: ClipOval(
        child: avatarUrl == null
            ? Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: context.textTheme.displaySmall?.copyWith(
                  color: context.colors.primary,
                  fontWeight: FontWeight.bold,
                ),
              )
            : avatarUrl!.startsWith('assets/')
                ? SvgPicture.asset(avatarUrl!, width: 108, height: 108)
                : Image.network(
                    avatarUrl!,
                    width: 108,
                    height: 108,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.person,
                      size: 40,
                      color: context.colors.primary,
                    ),
                  ),
      ),
    );
  }
}
