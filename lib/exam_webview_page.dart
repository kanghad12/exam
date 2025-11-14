import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'kiosk_mode_handler.dart'; // Handler Kiosk Mode

// Ganti dengan short link s.id Anda (placeholder)
const String sIdUrl = 'https://s.id/PASGN';

class ExamWebViewPage extends StatefulWidget {
  const ExamWebViewPage({super.key});

  @override
  State<ExamWebViewPage> createState() => _ExamWebViewPageState();
}

class _ExamWebViewPageState extends State<ExamWebViewPage> {
  // Controller untuk mengontrol WebView
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();

    // Panggil Kiosk Mode saat halaman ujian dimuat
    KioskModeHandler.startKioskMode();
    // 2. Aktifkan Blokir Screenshot/Screen Recording
    KioskModeHandler.enableScreenSecurity();

    // Inisialisasi controller WebView
    _controller = WebViewController()
      ..setJavaScriptMode(
        JavaScriptMode.unrestricted,
      ) // Diperlukan untuk Google Form
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Tampilkan loading bar di sini
          },
          onPageStarted: (String url) {},
          onPageFinished: (String url) async {
            // Deteksi halaman 'Terima Kasih' Google Forms (formResponse)
            if (url.contains('formResponse')) {
              debugPrint('Deteksi formResponse; meminta konfirmasi logout.');
              if (!mounted) return;

              final shouldLogout = await showDialog<bool>(
                context: context,
                barrierDismissible: false,
                builder: (context) => AlertDialog(
                  title: const Text('Ujian Selesai'),
                  content: const Text(
                    'Form sudah dikirim. Keluar dari sesi ujian sekarang?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Batal'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Keluar'),
                    ),
                  ],
                ),
              );

              if (shouldLogout == true) {
                _logout();
              } else {
                debugPrint('Peserta memilih untuk tidak keluar.');
              }
            }
          },
          onWebResourceError: (WebResourceError error) {},
          // Mencegah navigasi ke link luar yang tidak diizinkan; izinkan shortlink `s.id` dan target redirectnya
          onNavigationRequest: (NavigationRequest request) {
            final uri = Uri.tryParse(request.url);
            final host = uri?.host ?? '';
            final isShortLink = host == 's.id' || host.endsWith('.s.id');
            final isGoogleForm = request.url.startsWith(
              'https://docs.google.com/forms/',
            );
            if (isShortLink || isGoogleForm) {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(sIdUrl));
  }

  // Penting: Hentikan Kiosk Mode saat widget dihancurkan
  @override
  void dispose() {
    // 3. Hentikan Kiosk Mode saat widget dihancurkan
    KioskModeHandler.stopKioskMode();
    // 4. Nonaktifkan Blokir Screenshot saat widget dihancurkan
    KioskModeHandler.disableScreenSecurity();
    super.dispose();
  }

  // Fungsi untuk Logout (Jika diperlukan tombol Logout)
  Future<void> _logout() async {
    // 5. Hentikan Kiosk Mode dan Blokir Screenshot sebelum logout
    await KioskModeHandler.stopKioskMode();
    KioskModeHandler.disableScreenSecurity();
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar bisa disembunyikan untuk Full Screen mode, namun berguna untuk Logout/Judul
      appBar: AppBar(
        title: const Text('Ujian Berlangsung'),
        automaticallyImplyLeading:
            false, // Menyembunyikan tombol kembali default
        actions: [
          // Tombol Logout darurat/Admin
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: _logout,
            tooltip: 'Keluar Ujian',
          ),
        ],
      ),
      // Tampilkan WebView
      body: WebViewWidget(controller: _controller),
    );
  }
}
