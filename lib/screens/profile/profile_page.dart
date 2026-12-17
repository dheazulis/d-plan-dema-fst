import 'package:flutter/material.dart';
import '../auth/login_page.dart';

class ProfilePage extends StatelessWidget {
  final String? role;
  final String? department;
  final String? username;

  const ProfilePage({
    super.key,
    this.role,
    this.department,
    this.username,
  });

  static const Color primary = Color(0xFF176B5B);
  static const Color dark = Color(0xFF20312E);
  static const Color muted = Color(0xFF778581);
  static const Color background = Colors.white;

  bool get isLoggedIn => role != null && username != null;

  BoxDecoration _cardDecoration({
    double radius = 16,
    Color color = Colors.white,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: const Color(0xFFE5EAE8),
        width: 0.8,
      ),
      boxShadow: [
        BoxShadow(
          color: dark.withValues(alpha: 0.09),
          blurRadius: 12,
          offset: const Offset(0, 5),
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.8),
          blurRadius: 2,
          offset: const Offset(0, -1),
        ),
      ],
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Logout'),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun D-Plan?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true && context.mounted) {
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: dark),
        title: const Text(
          'Profil',
          style: TextStyle(
            color: dark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IDENTITAS APLIKASI
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: _cardDecoration(
                radius: 20,
                color: primary,
              ),
              child: const Column(
                children: [
                  CircleAvatar(
                    radius: 38,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.dashboard_rounded,
                      size: 42,
                      color: primary,
                    ),
                  ),
                  SizedBox(height: 14),
                  Text(
                    'D-Plan',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Manajemen Program Kerja DEMA FST',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 26),

            if (isLoggedIn) ...[
              const Text(
                'Informasi Akun',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
              const SizedBox(height: 14),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: _cardDecoration(),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 34,
                      backgroundColor: Color(0xFFE6F2EF),
                      child: Icon(
                        Icons.person,
                        color: primary,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      username!,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      role == 'BPH'
                          ? 'Badan Pengurus Harian'
                          : 'Kepala Departemen',
                      style: const TextStyle(
                        color: muted,
                        fontSize: 13,
                      ),
                    ),
                    const Divider(height: 28),
                    _infoRow('Username', username!),
                    const SizedBox(height: 14),
                    _infoRow('Peran', role!),
                    if (role == 'Kadep') ...[
                      const SizedBox(height: 14),
                      _infoRow('Departemen', department ?? '-'),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => _confirmLogout(context),
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade50,
                    foregroundColor: Colors.red.shade700,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ] else ...[
              const Text(
                'Akses Pengguna',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Masuk untuk mengelola dan memantau program kerja.',
                style: TextStyle(
                  fontSize: 12,
                  color: muted,
                ),
              ),
              const SizedBox(height: 16),

              _ProfileMenu(
                icon: Icons.groups_outlined,
                title: 'Login Kadep',
                subtitle: 'Kelola program kerja departemen',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const LoginPage(role: 'Kadep'),
                    ),
                  );
                },
              ),

              const SizedBox(height: 12),

              _ProfileMenu(
                icon: Icons.admin_panel_settings_outlined,
                title: 'Login BPH',
                subtitle: 'Pantau dan evaluasi seluruh departemen',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const LoginPage(role: 'BPH'),
                    ),
                  );
                },
              ),
            ],

            const SizedBox(height: 26),

            const Text(
              'Tentang Aplikasi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),
            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: _cardDecoration(),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'D-Plan merupakan aplikasi manajemen '
                    'program kerja DEMA Fakultas Sains dan Teknologi.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.6,
                      color: dark,
                    ),
                  ),
                  SizedBox(height: 14),
                  Divider(),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Versi Aplikasi',
                        style: TextStyle(
                          color: muted,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '1.0.0',
                        style: TextStyle(
                          color: dark,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Organisasi',
                        style: TextStyle(
                          color: muted,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        'DEMA FST',
                        style: TextStyle(
                          color: dark,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Center(
              child: Text(
                'D-Plan • DEMA FST',
                style: TextStyle(
                  fontSize: 11,
                  color: muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: muted,
            fontSize: 12,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: dark,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileMenu extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  static const Color primary = Color(0xFF176B5B);
  static const Color dark = Color(0xFF20312E);
  static const Color muted = Color(0xFF778581);

  const _ProfileMenu({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: dark.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFE5EAE8),
              width: 0.8,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F2EF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: primary,
                  size: 25,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
