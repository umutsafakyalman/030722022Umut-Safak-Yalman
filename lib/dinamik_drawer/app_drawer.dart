import 'package:flutter/material.dart';
import 'baglanti.dart';

/// Disaridan gelen [menuElemanlari] listesini drawer icinde gosterir.
///
/// Hocanin orijinal yapisindan farklı olarak:
///  * Header'da gradient + kullanici avatari + dinamik oge sayisi gosterilir.
///  * Liste bos ise zarif bir bos durum widget'i gozukur.
///  * Her oge sola kaydirilinca silinebilir (Dismissible) ve sira degisebilir.
///  * Bir ogeye dokununca silme degil, dis callback tetiklenir.
class AppDrawer extends StatelessWidget {
  final List<Baglanti> menuElemanlari;
  final String kullaniciAdi;
  final void Function(Baglanti secilen) onSecim;
  final void Function(int index) onSil;
  final void Function(int eskiIndex, int yeniIndex) onSiraDegistir;

  const AppDrawer({
    super.key,
    required this.menuElemanlari,
    required this.kullaniciAdi,
    required this.onSecim,
    required this.onSil,
    required this.onSiraDegistir,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          _Baslik(kullaniciAdi: kullaniciAdi, ogeSayisi: menuElemanlari.length),
          Expanded(
            child: menuElemanlari.isEmpty
                ? const _BosDurum()
                : ReorderableListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: menuElemanlari.length,
                    onReorder: onSiraDegistir,
                    itemBuilder: (context, index) {
                      final oge = menuElemanlari[index];
                      return Dismissible(
                        key: ValueKey('baglanti-$index-${oge.ad}-${oge.yol}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          color: Colors.redAccent,
                          child: const Icon(Icons.delete_outline,
                              color: Colors.white),
                        ),
                        onDismissed: (_) => onSil(index),
                        child: _BaglantiSatiri(
                          oge: oge,
                          onTap: () {
                            Navigator.pop(context);
                            onSecim(oge);
                          },
                        ),
                      );
                    },
                  ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline,
                    size: 16, color: Colors.grey[600]),
                const SizedBox(width: 6),
                Text(
                  'Sola kaydir = sil, basili tut = surukle',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Baslik extends StatelessWidget {
  final String kullaniciAdi;
  final int ogeSayisi;

  const _Baslik({required this.kullaniciAdi, required this.ogeSayisi});

  @override
  Widget build(BuildContext context) {
    final bashar = kullaniciAdi.isNotEmpty
        ? kullaniciAdi.substring(0, 1).toUpperCase()
        : '?';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3F51B5), Color(0xFF7E57C2)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Colors.white,
                child: Text(
                  bashar,
                  style: const TextStyle(
                    color: Color(0xFF3F51B5),
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kullaniciAdi.isEmpty ? 'Ziyaretci' : kullaniciAdi,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Hos geldin',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.account_tree,
                    color: Colors.white, size: 16),
                const SizedBox(width: 6),
                Text(
                  '$ogeSayisi baglanti',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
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

class _BaglantiSatiri extends StatelessWidget {
  final Baglanti oge;
  final VoidCallback onTap;

  const _BaglantiSatiri({required this.oge, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: oge.renk.withOpacity(0.15),
        child: Icon(oge.ikon, color: oge.renk),
      ),
      title: Text(
        oge.ad,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        oge.yol,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class _BosDurum extends StatelessWidget {
  const _BosDurum();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text(
              'Henuz baglanti eklenmedi',
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Asagidaki formdan yeni bir baglanti ekleyebilirsin.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
