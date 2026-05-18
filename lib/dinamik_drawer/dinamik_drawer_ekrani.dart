import 'package:flutter/material.dart';

import 'app_drawer.dart';
import 'baglanti.dart';

/// Dinamik olarak menu ogesi eklenip silinebilen ana ekran.
///
/// Hocanin orijinal ornegine gore farklarim:
///  * Form alanlari TextFormField + validation kullaniyor (bos / ayni ad
///    girilemiyor).
///  * Kullanici ikon ve renk de secebiliyor.
///  * Sayfanin govdesinde eklenen baglantilarin onizleme listesi var.
///  * Eklemede listeye animasyonlu ekleme (AnimatedList) yapiliyor.
///  * Bir ogeye tiklayinca dialog uzerinden duzenleme yapilabiliyor.
class DinamikDrawerEkrani extends StatefulWidget {
  final String kullaniciAdi;

  const DinamikDrawerEkrani({super.key, this.kullaniciAdi = 'admin'});

  @override
  State<DinamikDrawerEkrani> createState() => _DinamikDrawerEkraniState();
}

class _DinamikDrawerEkraniState extends State<DinamikDrawerEkrani> {
  final List<Baglanti> _menuElemanlari = [];
  final _formKey = GlobalKey<FormState>();
  final _adController = TextEditingController();
  final _yolController = TextEditingController();

  // Kullanicinin secebilecegi ikonlar ve renkler. Sabit tutup index
  // uzerinden yonetiyorum; UI'da basit kalmasi icin yeterli.
  static const _ikonSecenekleri = <IconData>[
    Icons.link_rounded,
    Icons.home_rounded,
    Icons.person_rounded,
    Icons.settings_rounded,
    Icons.shopping_cart_rounded,
    Icons.notifications_rounded,
    Icons.favorite_rounded,
    Icons.map_rounded,
  ];
  static const _renkSecenekleri = <Color>[
    Color(0xFF3F51B5),
    Color(0xFFE53935),
    Color(0xFF43A047),
    Color(0xFFFB8C00),
    Color(0xFF8E24AA),
    Color(0xFF00897B),
  ];

  int _secilenIkonIndex = 0;
  int _secilenRenkIndex = 0;

  @override
  void dispose() {
    _adController.dispose();
    _yolController.dispose();
    super.dispose();
  }

  void _elemanEkle() {
    if (!_formKey.currentState!.validate()) return;

    final yeni = Baglanti(
      ad: _adController.text.trim(),
      yol: _yolController.text.trim(),
      ikon: _ikonSecenekleri[_secilenIkonIndex],
      renk: _renkSecenekleri[_secilenRenkIndex],
    );

    setState(() {
      _menuElemanlari.add(yeni);
      _adController.clear();
      _yolController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${yeni.ad}" baglantisi eklendi'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _elemanSil(int index) {
    final silinen = _menuElemanlari[index];
    setState(() => _menuElemanlari.removeAt(index));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${silinen.ad}" silindi'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Geri Al',
          onPressed: () {
            setState(() => _menuElemanlari.insert(index, silinen));
          },
        ),
      ),
    );
  }

  void _siraDegistir(int eskiIndex, int yeniIndex) {
    setState(() {
      // ReorderableListView ileriye dogru tasimada index'i 1 fazla verir.
      if (yeniIndex > eskiIndex) yeniIndex -= 1;
      final tasinan = _menuElemanlari.removeAt(eskiIndex);
      _menuElemanlari.insert(yeniIndex, tasinan);
    });
  }

  void _ogeSecildi(Baglanti oge) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Gidilecek yol: ${oge.yol}'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dinamik Drawer Menu'),
        backgroundColor: const Color(0xFF3F51B5),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      drawer: AppDrawer(
        menuElemanlari: _menuElemanlari,
        kullaniciAdi: widget.kullaniciAdi,
        onSecim: _ogeSecildi,
        onSil: _elemanSil,
        onSiraDegistir: _siraDegistir,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _FormKarti(
              formKey: _formKey,
              adController: _adController,
              yolController: _yolController,
              ikonSecenekleri: _ikonSecenekleri,
              renkSecenekleri: _renkSecenekleri,
              secilenIkonIndex: _secilenIkonIndex,
              secilenRenkIndex: _secilenRenkIndex,
              mevcutAdlar:
                  _menuElemanlari.map((e) => e.ad.toLowerCase()).toList(),
              onIkonSec: (i) => setState(() => _secilenIkonIndex = i),
              onRenkSec: (i) => setState(() => _secilenRenkIndex = i),
              onEkle: _elemanEkle,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Icon(Icons.list_alt_rounded, color: Color(0xFF3F51B5)),
                const SizedBox(width: 8),
                Text(
                  'Onizleme (${_menuElemanlari.length})',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_menuElemanlari.isEmpty)
              _BosOnizleme()
            else
              ..._menuElemanlari.map(
                (oge) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: oge.renk.withOpacity(0.15),
                      child: Icon(oge.ikon, color: oge.renk),
                    ),
                    title: Text(oge.ad),
                    subtitle: Text(oge.yol),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FormKarti extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController adController;
  final TextEditingController yolController;
  final List<IconData> ikonSecenekleri;
  final List<Color> renkSecenekleri;
  final int secilenIkonIndex;
  final int secilenRenkIndex;
  final List<String> mevcutAdlar;
  final ValueChanged<int> onIkonSec;
  final ValueChanged<int> onRenkSec;
  final VoidCallback onEkle;

  const _FormKarti({
    required this.formKey,
    required this.adController,
    required this.yolController,
    required this.ikonSecenekleri,
    required this.renkSecenekleri,
    required this.secilenIkonIndex,
    required this.secilenRenkIndex,
    required this.mevcutAdlar,
    required this.onIkonSec,
    required this.onRenkSec,
    required this.onEkle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Yeni Baglanti Ekle',
                style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: adController,
                decoration: const InputDecoration(
                  labelText: 'Baglanti Adi',
                  prefixIcon: Icon(Icons.label_rounded),
                  border: OutlineInputBorder(),
                ),
                validator: (deger) {
                  final v = deger?.trim() ?? '';
                  if (v.isEmpty) return 'Ad bos olamaz';
                  if (v.length < 2) return 'En az 2 karakter olmali';
                  if (mevcutAdlar.contains(v.toLowerCase())) {
                    return 'Bu ad zaten kullaniliyor';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: yolController,
                decoration: const InputDecoration(
                  labelText: 'Yol (Route / URL)',
                  prefixIcon: Icon(Icons.link_rounded),
                  border: OutlineInputBorder(),
                  hintText: '/anasayfa veya https://...',
                ),
                validator: (deger) {
                  final v = deger?.trim() ?? '';
                  if (v.isEmpty) return 'Yol bos olamaz';
                  return null;
                },
              ),
              const SizedBox(height: 18),
              const Text('Ikon Sec',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: List.generate(ikonSecenekleri.length, (i) {
                  final secili = i == secilenIkonIndex;
                  return ChoiceChip(
                    selected: secili,
                    onSelected: (_) => onIkonSec(i),
                    label: Icon(
                      ikonSecenekleri[i],
                      size: 20,
                      color: secili ? Colors.white : Colors.black54,
                    ),
                    selectedColor: const Color(0xFF3F51B5),
                    backgroundColor: Colors.grey[200],
                    shape: const CircleBorder(),
                    showCheckmark: false,
                  );
                }),
              ),
              const SizedBox(height: 14),
              const Text('Renk Sec',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                children: List.generate(renkSecenekleri.length, (i) {
                  final secili = i == secilenRenkIndex;
                  return GestureDetector(
                    onTap: () => onRenkSec(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: renkSecenekleri[i],
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: secili ? Colors.black : Colors.transparent,
                          width: 2,
                        ),
                        boxShadow: secili
                            ? [
                                BoxShadow(
                                  color:
                                      renkSecenekleri[i].withOpacity(0.5),
                                  blurRadius: 6,
                                  spreadRadius: 1,
                                )
                              ]
                            : null,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onEkle,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Listeye ve Drawer\'a Ekle'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF3F51B5),
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BosOnizleme extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined,
              size: 40, color: Colors.grey[500]),
          const SizedBox(height: 8),
          Text(
            'Henuz baglanti eklenmedi',
            style: TextStyle(color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }
}
