import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _supabase = SupabaseService();
  late Future<Map<String, dynamic>?> _profilFuture;

  @override
  void initState() {
    super.initState();
    _profilFuture = _supabase.getCurrentProfile();
  }

  Future<void> _yenile() async {
    setState(() {
      _profilFuture = _supabase.getCurrentProfile();
    });
  }

  Future<void> _cikisYap() async {
    await _supabase.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _profilFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Hata: ${snapshot.error}'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _yenile,
                      child: const Text('Tekrar Dene'),
                    ),
                  ],
                ),
              ),
            );
          }

          final profile = snapshot.data;
          if (profile == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.person_off, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text('Profil bilgisi bulunamadi.'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _cikisYap,
                      child: const Text('Cikis Yap'),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _yenile,
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 280.0,
                  pinned: true,
                  backgroundColor: Colors.deepPurple,
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.logout, color: Colors.white),
                      tooltip: 'Cikis Yap',
                      onPressed: _cikisYap,
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    centerTitle: true,
                    title: Text(
                      profile['ad'] ?? 'Kullanici',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.deepPurple,
                                Colors.black87,
                              ],
                            ),
                          ),
                        ),
                        Center(
                          child: CircleAvatar(
                            radius: 65,
                            backgroundColor: Colors.white24,
                            child: CircleAvatar(
                              radius: 60,
                              backgroundImage: NetworkImage(
                                profile['resimurl'] ??
                                    'https://via.placeholder.com/150',
                              ),
                              onBackgroundImageError: (_, __) {},
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 20),
                    Column(
                      children: [
                        Text(
                          '@${profile['kullaniciadi'] ?? 'kullanici'}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 32.0),
                          child: Text(
                            profile['ozgecmis'] ?? 'Yazilim Gelistirici',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 25),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _IstatistikNesnesi(
                          label: 'Gonderi',
                          value:
                              profile['gonderisayisi']?.toString() ?? '0',
                        ),
                        _IstatistikNesnesi(
                          label: 'Takipci',
                          value:
                              profile['takpcisayisi']?.toString() ?? '0',
                        ),
                        _IstatistikNesnesi(
                          label: 'Takip',
                          value: profile['takipedilenlersayisi']
                                  ?.toString() ??
                              '0',
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 40.0, vertical: 20),
                      child: Divider(thickness: 1),
                    ),
                    _BilgiSatiri(
                      icon: Icons.person,
                      title: 'Ad Soyad',
                      value: profile['ad'] ?? '-',
                    ),
                    _BilgiSatiri(
                      icon: Icons.alternate_email,
                      title: 'Kullanici Adi',
                      value: profile['kullaniciadi'] ?? '-',
                    ),
                    _BilgiSatiri(
                      icon: Icons.email_outlined,
                      title: 'E-posta',
                      value: profile['eposta'] ??
                          _supabase.currentUser?.email ??
                          '-',
                    ),
                    _BilgiSatiri(
                      icon: Icons.fingerprint,
                      title: 'Kullanici ID',
                      value: profile['id']?.toString() ?? '-',
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 24.0),
                      child: ElevatedButton.icon(
                        onPressed: _cikisYap,
                        icon: const Icon(Icons.logout),
                        label: const Text('Cikis Yap'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ]),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _IstatistikNesnesi extends StatelessWidget {
  final String label;
  final String value;

  const _IstatistikNesnesi({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(color: Colors.grey, fontSize: 14)),
      ],
    );
  }
}

class _BilgiSatiri extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _BilgiSatiri({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.deepPurple),
      title: Text(title,
          style: const TextStyle(fontSize: 13, color: Colors.grey)),
      subtitle: Text(
        value,
        style: const TextStyle(
            fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87),
      ),
    );
  }
}
