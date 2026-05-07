import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import 'profile_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _adKontrolcusu = TextEditingController();
  final _kullaniciAdiKontrolcusu = TextEditingController();
  final _epostaKontrolcusu = TextEditingController();
  final _sifreKontrolcusu = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _supabase = SupabaseService();

  bool _yukleniyor = false;
  bool _sifreGizli = true;

  @override
  void dispose() {
    _adKontrolcusu.dispose();
    _kullaniciAdiKontrolcusu.dispose();
    _epostaKontrolcusu.dispose();
    _sifreKontrolcusu.dispose();
    super.dispose();
  }

  Future<void> _kayitOl() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _yukleniyor = true);
    try {
      final response = await _supabase.signUp(
        eposta: _epostaKontrolcusu.text.trim(),
        sifre: _sifreKontrolcusu.text,
        ad: _adKontrolcusu.text.trim(),
        kullaniciadi: _kullaniciAdiKontrolcusu.text.trim(),
      );

      if (!mounted) return;

      if (response.session != null) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const ProfileScreen()),
          (route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Kayit basarili. E-postanizi dogrulayip giris yapin.',
            ),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kayit basarisiz: $e')),
      );
    } finally {
      if (mounted) setState(() => _yukleniyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kayit Ol'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.person_add_alt_1,
                  size: 80,
                  color: Colors.deepPurple,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Yeni Hesap Olustur',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _adKontrolcusu,
                  decoration: const InputDecoration(
                    labelText: 'Ad Soyad',
                    prefixIcon: Icon(Icons.badge_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (deger) =>
                      (deger == null || deger.trim().isEmpty)
                          ? 'Ad soyad giriniz'
                          : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _kullaniciAdiKontrolcusu,
                  decoration: const InputDecoration(
                    labelText: 'Kullanici Adi',
                    prefixIcon: Icon(Icons.alternate_email),
                    border: OutlineInputBorder(),
                  ),
                  validator: (deger) {
                    if (deger == null || deger.trim().isEmpty) {
                      return 'Kullanici adi giriniz';
                    }
                    if (deger.trim().length < 3) {
                      return 'En az 3 karakter olmali';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _epostaKontrolcusu,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'E-posta',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (deger) {
                    if (deger == null || deger.trim().isEmpty) {
                      return 'E-posta giriniz';
                    }
                    if (!deger.contains('@')) return 'Gecerli e-posta giriniz';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _sifreKontrolcusu,
                  obscureText: _sifreGizli,
                  decoration: InputDecoration(
                    labelText: 'Sifre',
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(_sifreGizli
                          ? Icons.visibility_off
                          : Icons.visibility),
                      onPressed: () =>
                          setState(() => _sifreGizli = !_sifreGizli),
                    ),
                  ),
                  validator: (deger) {
                    if (deger == null || deger.isEmpty) return 'Sifre giriniz';
                    if (deger.length < 6) return 'En az 6 karakter olmali';
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _yukleniyor ? null : _kayitOl,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _yukleniyor
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Kayit Ol',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Zaten hesabiniz var mi? '),
                    TextButton(
                      onPressed: _yukleniyor
                          ? null
                          : () => Navigator.pop(context),
                      child: const Text('Giris Yap'),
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
