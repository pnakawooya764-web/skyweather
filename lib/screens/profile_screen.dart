import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../utils/app_colors.dart';
import '../widgets/app_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String userName = 'Sky Weather User';
  String userEmail = '';
  String? _pictureUrl;
  bool _loadingProfile = true;
  final _profileService = ProfileService();
  final _authService = AuthService();
  final _imagePicker = ImagePicker();

  static const Color profileBlue = Color(0xFF1B329E);
  static const Color cardBlue = Color(0xFF2945A9);
  static const Color outlineBlue = Color(0xFF4965C0);
  static const Color cyan = Color(0xFF00E5F0);

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await _profileService.getProfile();
      final path = profile['profile_image_url'] as String?;
      final signedUrl = path == null
          ? null
          : await _profileService.signedPictureUrl(path);
      if (!mounted) return;
      setState(() {
        userName = (profile['full_name'] as String?)?.isNotEmpty == true
            ? profile['full_name'] as String
            : 'Sky Weather User';
        userEmail =
            _authService.currentUser?.email ??
            profile['email'] as String? ??
            '';
        _pictureUrl = signedUrl;
        _loadingProfile = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        userEmail = _authService.currentUser?.email ?? '';
        _loadingProfile = false;
      });
    }
  }

  Future<void> _chooseProfilePicture() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (bytes.length > 5 * 1024 * 1024) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Choose an image smaller than 5 MB.')),
          );
        }
        return;
      }
      final extension = image.name.split('.').last.toLowerCase();
      if (!{'jpg', 'jpeg', 'png', 'webp'}.contains(extension)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Choose a JPEG, PNG, or WebP image.')),
          );
        }
        return;
      }
      final path = await _profileService.uploadPicture(bytes, extension);
      await _profileService.updateProfile({'profile_image_url': path});
      final url = await _profileService.signedPictureUrl(path);
      if (mounted) setState(() => _pictureUrl = url);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not upload profile picture.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: profileBlue,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 4),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'My Profile',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Settings',
                    onPressed: () {
                      Navigator.pushNamed(context, '/settings');
                    },
                    icon: const Icon(
                      Icons.settings_outlined,
                      color: Colors.white,
                      size: 17,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    const SizedBox(height: 3),

                    // Profile photo with camera icon
                    Stack(
                      children: [
                        Container(
                          width: 72,
                          height: 82,
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            border: Border.all(color: outlineBlue),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: _pictureUrl == null
                              ? Image.asset(
                                  'lib/models/assets/images/profile.jpg',
                                  width: 72,
                                  height: 82,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(
                                        Icons.person,
                                        size: 48,
                                        color: Colors.white70,
                                      ),
                                )
                              : Image.network(
                                  _pictureUrl!,
                                  width: 72,
                                  height: 82,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(
                                        Icons.person,
                                        size: 48,
                                        color: Colors.white70,
                                      ),
                                ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: InkWell(
                            onTap: _chooseProfilePicture,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: cyan,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: profileBlue,
                                  width: 1,
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                color: profileBlue,
                                size: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    Text(
                      userName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      _loadingProfile ? 'Loading profile…' : userEmail,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 7,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Statistics
                    Row(
                      children: [
                        Expanded(child: _stat('8', 'Cities Saved')),
                        const SizedBox(width: 6),
                        Expanded(child: _stat('124', 'Days Active')),
                      ],
                    ),

                    const SizedBox(height: 13),

                    // Edit Profile and Change Password
                    Container(
                      decoration: BoxDecoration(
                        color: cardBlue,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: outlineBlue),
                      ),
                      child: Column(
                        children: [
                          _menu(
                            icon: Icons.person_outline,
                            title: 'Edit Profile',
                            onTap: _editProfile,
                          ),
                          Container(height: 1, color: outlineBlue),
                          _menu(
                            icon: Icons.lock_outline,
                            title: 'Change Password',
                            onTap: _changePassword,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 35),

                    // Sign Out
                    SizedBox(
                      width: double.infinity,
                      height: 32,
                      child: OutlinedButton(
                        onPressed: _signOut,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: cyan, width: 1),
                          shape: const StadiumBorder(),
                        ),
                        child: const Text(
                          'Sign Out',
                          style: TextStyle(color: Colors.white, fontSize: 9),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Existing bottom navigation
            const BottomNav(selected: 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _stat(String number, String label) {
    return Container(
      height: 43,
      decoration: BoxDecoration(
        color: cardBlue,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: outlineBlue),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 7),
          ),
        ],
      ),
    );
  }

  Widget _menu({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        height: 27,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 12),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontSize: 9),
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white70, size: 15),
            ],
          ),
        ),
      ),
    );
  }

  void _editProfile() {
    final nameController = TextEditingController(text: userName);
    final emailController = TextEditingController(text: userEmail);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: profileBlue,
        title: const Text(
          'Edit Profile',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: _decoration('Full Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(color: Colors.white),
              decoration: _decoration('Email Address'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty ||
                  emailController.text.trim().isEmpty) {
                return;
              }

              try {
                final newEmail = emailController.text.trim();
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(newEmail)) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Enter a valid email address.'),
                    ),
                  );
                  return;
                }
                await _profileService.updateProfile({
                  'full_name': nameController.text.trim(),
                });
                if (newEmail != userEmail) {
                  await _authService.updateEmail(newEmail);
                }
                if (!mounted || !dialogContext.mounted) return;
                setState(() {
                  userName = nameController.text.trim();
                  if (newEmail == userEmail) userEmail = newEmail;
                });
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  SnackBar(
                    content: Text(
                      newEmail == userEmail
                          ? 'Profile updated.'
                          : 'Profile updated. Confirm the email change from your inbox.',
                    ),
                  ),
                );
              } catch (_) {
                if (!mounted || !dialogContext.mounted) return;
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Could not update profile. Sign in and try again.',
                    ),
                  ),
                );
              }
            },
            child: const Text('Save', style: TextStyle(color: cyan)),
          ),
        ],
      ),
    );
  }

  void _changePassword() {
    final passwordController = TextEditingController();
    final confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: profileBlue,
        title: const Text(
          'Change Password',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: passwordController,
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: _decoration('New Password'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmController,
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: _decoration('Confirm Password'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (passwordController.text.isEmpty ||
                  passwordController.text != confirmController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Passwords do not match.')),
                );
                return;
              }
              if (passwordController.text.length < 8) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Password must be at least 8 characters.'),
                  ),
                );
                return;
              }

              try {
                await _authService.updatePassword(passwordController.text);
                if (!mounted || !dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password updated.')),
                );
              } catch (_) {
                if (!mounted || !dialogContext.mounted) return;
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Could not update password. Sign in again and retry.',
                    ),
                  ),
                );
              }
            },
            child: const Text('Update', style: TextStyle(color: cyan)),
          ),
        ],
      ),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: outlineBlue),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: cyan),
      ),
    );
  }

  void _signOut() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: profileBlue,
        title: const Text('Sign Out', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Are you sure you want to sign out?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _authService.logout();
                if (!mounted || !dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                Navigator.pushNamedAndRemoveUntil(
                  dialogContext,
                  '/login',
                  (route) => false,
                );
              } catch (_) {
                if (!mounted || !dialogContext.mounted) return;
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text('Could not sign out. Check your connection.'),
                  ),
                );
              }
            },
            child: const Text('Sign Out', style: TextStyle(color: cyan)),
          ),
        ],
      ),
    );
  }
}
