import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/controllers/auth_provider.dart';
import '../providers/profile_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameC;
  late final TextEditingController _emailC;
  late final TextEditingController _phoneC;
  final TextEditingController _passwordC = TextEditingController(); // optional
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameC  = TextEditingController(text: user?.name ?? '');
    _emailC = TextEditingController(text: user?.email ?? '');
    _phoneC = TextEditingController(text: user?.phoneNo ?? '');
  }

  @override
  void dispose() {
    _nameC.dispose();
    _emailC.dispose();
    _phoneC.dispose();
    _passwordC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final pp = context.read<ProfileProvider>();

    try {
      await pp.update(
        name: _nameC.text.trim(),
        email: _emailC.text.trim(),
        phoneNo: _phoneC.text.trim(),
        password: _passwordC.text.trim().isEmpty ? null : _passwordC.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
      FocusScope.of(context).unfocus();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is Exception ? e.toString().substring(11) : 'An unexpected error occurred.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<ProfileProvider>().isLoading;
    final name = context.read<AuthProvider>().user?.name ?? '';
    final initials = name.isEmpty
        ? 'U'
        : name.trim().split(RegExp(r'\s+')).map((e) => e.isNotEmpty ? e[0].toUpperCase() : '').take(2).join();

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('My Profile', style: TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Stack(
        children: [
          const _BackgroundBlobs(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Column(
                children: [
                  // Header card with avatar
                  _HeaderCard(
                    initials: initials,
                    name: name,
                    onEditAvatar: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Avatar change coming soon')),
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // Form cards
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _GlassCard(
                          title: const _SectionTitle(icon: Icons.badge_outlined, label: 'Contact'),
                          child: Column(
                            children: [
                              _fancyField(
                                controller: _nameC,
                                label: 'Name',
                                prefixIcon: Icons.person_outline_rounded,
                                validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Enter name' : null,
                              ),
                              const SizedBox(height: 12),
                              _fancyField(
                                controller: _emailC,
                                label: 'Email',
                                prefixIcon: Icons.alternate_email,
                                keyboardType: TextInputType.emailAddress,
                                validator: (v) {
                                  final t = v?.trim() ?? '';
                                  if (t.isEmpty) return 'Enter email';
                                  final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                                  if (!emailRegex.hasMatch(t)) return 'Enter a valid email address';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              _fancyField(
                                controller: _phoneC,
                                label: 'Mobile no',
                                prefixIcon: Icons.phone_iphone,
                                keyboardType: TextInputType.phone,
                                validator: (v) {
                                  final t = v?.trim() ?? '';
                                  if (t.isEmpty) return 'Enter phone number';
                                  final phoneRegex = RegExp(r'^[0-9]{10}$');
                                  if (!phoneRegex.hasMatch(t)) return 'Enter a valid 10-digit phone number';
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        _GlassCard(
                          title: const _SectionTitle(icon: Icons.lock_outline_rounded, label: 'Security'),
                          child: Column(
                            children: [
                              _fancyField(
                                controller: _passwordC,
                                label: 'New Password (optional)',
                                prefixIcon: Icons.password_rounded,
                                obscure: _obscure,
                                suffixIcon: IconButton(
                                  icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                                  onPressed: () => setState(() => _obscure = !_obscure),
                                ),
                                validator: (v) {
                                  final t = v?.trim() ?? '';
                                  if (t.isEmpty) return null; // optional
                                  if (t.length < 6) return 'Min 6 characters';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.info_outline, size: 16, color: Color(0xFF6B7280)),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'Use at least 6 characters for better security.',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: Colors.black.withOpacity(0.65),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Save button (same action)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: loading ? null : _save,
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.red,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (loading)
                                  const SizedBox(
                                    width: 20, height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                else
                                  const Icon(Icons.save_rounded),
                                const SizedBox(width: 8),
                                Text(
                                  loading ? 'Saving...' : 'SAVE',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Fancy field: UI-only improvements, same behavior ---
  Widget _fancyField({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
    bool obscure = false,
    Widget? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
    IconData? prefixIcon,
  }) {
    return Focus(
      child: Builder(
        builder: (context) {
          final hasFocus = Focus.of(context).hasFocus;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: hasFocus ? const Color(0xFF2563EB) : Colors.black.withOpacity(0.10),
                width: hasFocus ? 1.6 : 1,
              ),
              boxShadow: hasFocus
                  ? [BoxShadow(color: const Color(0xFF2563EB).withOpacity(0.12), blurRadius: 16, offset: const Offset(0, 6))]
                  : [],
              color: Colors.white,
            ),
            child: TextFormField(
              controller: controller,
              validator: validator,
              obscureText: obscure,
              keyboardType: keyboardType,
              style: const TextStyle(fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                labelText: label,
                prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
                suffixIcon: suffixIcon,
                filled: true,
                fillColor: Colors.grey[50],
                contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
          );
        },
      ),
    );
  }
}

/* -------------------- Small UI pieces -------------------- */

class _BackgroundBlobs extends StatelessWidget {
  const _BackgroundBlobs();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF7F9FF), Color(0xFFFFFFFF)],
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
              ),
            ),
          ),
          Positioned(
            top: -30, left: -20,
            child: _Blob(color: const Color(0xFF93C5FD).withOpacity(0.35), size: 140),
          ),
          Positioned(
            top: 100, right: -20,
            child: _Blob(color: const Color(0xFF818CF8).withOpacity(0.25), size: 120),
          ),
          Positioned(
            bottom: -10, left: -10,
            child: _Blob(color: const Color(0xFF60A5FA).withOpacity(0.20), size: 110),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  final Color color;
  final double size;
  const _Blob({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size),
        boxShadow: [BoxShadow(color: color, blurRadius: 60, spreadRadius: 10)],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final String initials;
  final String name;
  final VoidCallback onEditAvatar;
  const _HeaderCard({required this.initials, required this.name, required this.onEditAvatar});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEEF2FF), Color(0xFFE0EAFF)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF93C5FD).withOpacity(0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: const Color(0xFF4338CA).withOpacity(0.12),
                child: Text(
                  initials,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF4338CA)),
                ),
              ),
              Positioned(
                bottom: -2,
                right: -2,
                child: InkWell(
                  onTap: onEditAvatar,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 6)],
                    ),
                    child: const Icon(Icons.edit, size: 14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? 'Your profile' : name,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Keep your details up to date',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.black.withOpacity(0.65),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget title;
  final Widget child;
  const _GlassCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withOpacity(0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Align(alignment: Alignment.centerLeft, child: title),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String label;
  const _SectionTitle({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF2563EB)),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
      ],
    );
  }
}