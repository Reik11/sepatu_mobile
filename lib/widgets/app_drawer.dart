import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final String name = authProvider.userName ?? 'Tamu';
    final String email = authProvider.userEmail ?? 'guest@neakers.com';
    final bool isGuest = authProvider.isGuest;

    return Drawer(
      child: Column(
        children: [
          // Drawer Header
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              color: Color(0xFF1E293B),
              border: Border(
                bottom: BorderSide(color: Color(0xFF334155), width: 1),
              ),
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: isGuest ? Colors.amber : const Color(0xFF6366F1),
              child: Text(
                name[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            accountName: Row(
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                if (isGuest) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.2),
                      border: Border.all(color: Colors.amber),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'GUEST',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            accountEmail: Text(
              email,
              style: const TextStyle(color: Color(0xFF94A3B8)),
            ),
          ),

          // Menu List
          ListTile(
            leading: const Icon(Icons.home_outlined, color: Color(0xFF94A3B8)),
            title: const Text('Beranda', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context); // close drawer
              final currentRoute = ModalRoute.of(context)?.settings.name;
              if (currentRoute != '/home') {
                Navigator.pushReplacementNamed(context, '/home');
              }
            },
          ),
          
          ListTile(
            leading: const Icon(Icons.grid_view_outlined, color: Color(0xFF94A3B8)),
            title: const Text('Katalog Sepatu', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              final currentRoute = ModalRoute.of(context)?.settings.name;
              if (currentRoute == '/home') {
                Navigator.pushNamed(context, '/catalog');
              } else if (currentRoute != '/catalog') {
                Navigator.pushReplacementNamed(context, '/catalog');
              }
            },
          ),

          ListTile(
            leading: const Icon(Icons.shopping_cart_outlined, color: Color(0xFF94A3B8)),
            title: const Text('Keranjang Belanja', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/cart');
            },
          ),

          ListTile(
            leading: Icon(
              Icons.receipt_long_outlined,
              color: isGuest ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
            ),
            title: Text(
              'Pesanan Saya',
              style: TextStyle(
                color: isGuest ? const Color(0xFF64748B) : Colors.white,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              if (isGuest) {
                _showLoginAlert(context);
              } else {
                Navigator.pushNamed(context, '/orders');
              }
            },
          ),
          
          const Divider(color: Color(0xFF334155)),

          ListTile(
            leading: const Icon(Icons.info_outline, color: Color(0xFF94A3B8)),
            title: const Text('Tentang Kami', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              _showAboutDialog(context);
            },
          ),

          const Spacer(),

          // Logout Button
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text('Keluar', style: TextStyle(color: Colors.redAccent)),
            onTap: () {
              authProvider.logout();
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _showLoginAlert(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('Fitur Terkunci', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Anda sedang masuk sebagai Tamu. Silakan login terlebih dahulu untuk mengakses riwayat transaksi.',
          style: TextStyle(color: Color(0xFF94A3B8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1)),
            child: const Text('Login Sekarang', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Row(
          children: [
            Icon(Icons.bolt_rounded, color: Color(0xFF6366F1)),
            SizedBox(width: 8),
            Text('SoleSteps Mobile', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Versi: 1.0.0 (BNSP)', style: TextStyle(color: Color(0xFF94A3B8))),
            SizedBox(height: 8),
            Text(
              'Aplikasi Penjualan Sepatu Premium untuk Sertifikasi Junior Mobile Programmer.',
              style: TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
            ),
            SizedBox(height: 12),
            Text('Tech Stack:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            Text('- Flutter (Mobile Client)', style: TextStyle(color: Color(0xFF94A3B8))),
            Text('- Laravel 11 & Supabase (Backend API)', style: TextStyle(color: Color(0xFF94A3B8))),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup', style: TextStyle(color: Color(0xFF6366F1))),
          ),
        ],
      ),
    );
  }
}
