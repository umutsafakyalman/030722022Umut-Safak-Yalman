import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase Auth + tblprofil tablo islemleri icin singleton servis.
class SupabaseService {
  static final SupabaseService ornek = SupabaseService._internal();
  factory SupabaseService() => ornek;
  SupabaseService._internal();

  final SupabaseClient client = Supabase.instance.client;

  User? get currentUser => client.auth.currentUser;
  bool get isLoggedIn => currentUser != null;

  Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  /// Email + sifre ile giris yapar.
  Future<AuthResponse> signIn({
    required String eposta,
    required String sifre,
  }) async {
    return await client.auth.signInWithPassword(
      email: eposta,
      password: sifre,
    );
  }

  /// Yeni kullanici kaydi olusturur ve tblprofil tablosuna profil satiri ekler.
  Future<AuthResponse> signUp({
    required String eposta,
    required String sifre,
    required String ad,
    required String kullaniciadi,
  }) async {
    final response = await client.auth.signUp(
      email: eposta,
      password: sifre,
      data: {'ad': ad, 'kullaniciadi': kullaniciadi},
    );

    final user = response.user;
    if (user != null) {
      await client.from('tblprofil').insert({
        'id': user.id,
        'ad': ad,
        'kullaniciadi': kullaniciadi,
        'eposta': eposta,
        'ozgecmis': 'Yazilim Gelistirici',
        'resimurl': 'https://via.placeholder.com/150',
        'gonderisayisi': 0,
        'takpcisayisi': 0,
        'takipedilenlersayisi': 0,
      });
    }

    return response;
  }

  Future<void> signOut() async {
    await client.auth.signOut();
  }

  /// Giris yapmis kullanicinin profil bilgilerini getirir.
  Future<Map<String, dynamic>?> getCurrentProfile() async {
    if (currentUser == null) return null;
    try {
      final response = await client
          .from('tblprofil')
          .select()
          .eq('id', currentUser!.id)
          .maybeSingle();
      return response;
    } catch (e) {
      print('Profil cekme hatasi: $e');
      return null;
    }
  }

  Future<void> updateProfile(Map<String, dynamic> updates) async {
    if (currentUser == null) {
      throw Exception('Oturum acik degil');
    }
    await client
        .from('tblprofil')
        .update(updates)
        .eq('id', currentUser!.id);
  }
}
