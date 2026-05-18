import 'package:flutter/material.dart';

import 'dinamik_drawer_ekrani.dart';

/// Basit bir giris ekrani - hocanin orijinal LoginView'i ile ayni amac
/// (admin / 1234) ama gorsel olarak modernize edilmis hali.
///
/// Farklar:
///  * Sifre alaninda goz ikonu ile gizleme/gosterme.
///  * Form validation ile kullanici bos giris yapamiyor.
///  * Yanlis giriste alan border'i kirmiziya donuyor (ErrorBorder).
///  * Arka planda yumusak gradient.
class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final _formKey = GlobalKey<FormState>();
  final _kullaniciController = TextEditingController();
  final _sifreController = TextEditingController();
  bool _sifreGizli = true;
  bool _yukleniyor = false;

  @override
  void dispose() {
    _kullaniciController.dispose();
    _sifreController.dispose();
    super.dispose();
  }

  Future<void> _girisYap() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _yukleniyor = true);
    // Gercek bir API olmadigi icin kucuk bir gecikme ile his veriyoruz.
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _yukleniyor = false);

    final kullanici = _kullaniciController.text.trim();
    final sifre = _sifreController.text;

    if (kullanici == 'admin' && sifre == '1234') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DinamikDrawerEkrani(kullaniciAdi: kullanici),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hatali kullanici adi veya sifre!'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3F51B5), Color(0xFF7E57C2)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircleAvatar(
                          radius: 36,
                          backgroundColor: Color(0xFF3F51B5),
                          child: Icon(Icons.lock_outline,
                              color: Colors.white, size: 36),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Giris Yap',
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Dinamik Drawer uygulamasina hos geldin',
                          style: TextStyle(
                              color: Colors.grey[600], fontSize: 13),
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _kullaniciController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Kullanici Adi',
                            prefixIcon: Icon(Icons.person_outline),
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Kullanici adi bos olamaz'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _sifreController,
                          obscureText: _sifreGizli,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _girisYap(),
                          decoration: InputDecoration(
                            labelText: 'Sifre',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(_sifreGizli
                                  ? Icons.visibility_off
                                  : Icons.visibility),
                              onPressed: () => setState(
                                  () => _sifreGizli = !_sifreGizli),
                            ),
                            border: const OutlineInputBorder(),
                          ),
                          validator: (v) => (v == null || v.isEmpty)
                              ? 'Sifre bos olamaz'
                              : null,
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _yukleniyor ? null : _girisYap,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF3F51B5),
                              minimumSize: const Size.fromHeight(50),
                            ),
                            child: _yukleniyor
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : const Text(
                                    'Giris Yap',
                                    style: TextStyle(fontSize: 16),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Ipucu: admin / 1234',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
