
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'dashboard_page.dart';

/// Halaman login administrator INVENTARIS LAB.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

/// Mengelola input, autentikasi, dan tampilan halaman login.
class _LoginPageState extends State<LoginPage> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool isPasswordVisible = false;
  bool isAuthenticating = false;

  // ==========================================
  // FIREBASE LOGIN
  // ==========================================

  /// Melakukan autentikasi dan memeriksa hak akses administrator.
  Future<void> login() async {
    if (isAuthenticating) return;

    final email = usernameController.text.trim();
    final password = passwordController.text;

    // Memastikan email dan password telah diisi.
    if (email.isEmpty || password.isEmpty) {
      showMessage('Email dan password wajib diisi', Colors.orange);
      return;
    }

    setState(() => isAuthenticating = true);

    try {
      // Memverifikasi akun melalui Firebase Authentication.
      final credential =
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;

      if (user == null) {
        throw Exception('Data pengguna tidak ditemukan');
      }

      // Mengambil profil pengguna berdasarkan UID Firebase.
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!userDoc.exists) {
        await FirebaseAuth.instance.signOut();
        throw Exception('Profil pengguna belum terdaftar di Firestore');
      }

      final userData = userDoc.data()!;

      // Memastikan akun aktif dan memiliki role administrator.
      if (userData['aktif'] != true || userData['role'] != 'admin') {
        await FirebaseAuth.instance.signOut();
        throw Exception('Akun tidak aktif atau bukan Administrator');
      }

      if (!mounted) return;

      showMessage('Login berhasil. Selamat datang!', Colors.green);

      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      // Membuka dashboard dan mengganti halaman login.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardPage()),
      );
    } on FirebaseAuthException catch (e) {
      // Menyesuaikan pesan berdasarkan kode error Firebase.
      String message;

      switch (e.code) {
        case 'invalid-email':
          message = 'Format email tidak valid';
          break;
        case 'user-not-found':
        case 'invalid-credential':
        case 'wrong-password':
          message = 'Email atau password salah';
          break;
        case 'user-disabled':
          message = 'Akun telah dinonaktifkan';
          break;
        case 'too-many-requests':
          message = 'Terlalu banyak percobaan login';
          break;
        default:
          message = 'Login gagal: ${e.message ?? e.code}';
      }

      if (mounted) {
        showMessage(message, Colors.red);
      }
    } catch (e) {
      // Menampilkan pesan kesalahan selain error autentikasi.
      if (mounted) {
        showMessage(
          e.toString().replaceFirst('Exception: ', ''),
          Colors.red,
        );
      }
    } finally {
      // Mengakhiri status loading setelah proses login selesai.
      if (mounted) {
        setState(() => isAuthenticating = false);
      }
    }
  }

  /// Menampilkan notifikasi hasil proses login.
  void showMessage(String message, Color color) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // Membersihkan controller ketika halaman ditutup.
  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF071B55),
              Color(0xFF063C91),
              Color(0xFF0878D8),
              Color(0xFF061B50),
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -100,
              left: -100,
              child: _glowCircle(
                300,
                const Color(0xFF12A8FF),
              ),
            ),
            Positioned(
              bottom: -120,
              right: -80,
              child: _glowCircle(
                320,
                const Color(0xFF27D76C),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Menentukan layout berdasarkan ukuran layar.
                  final shortestSide =
                      constraints.biggest.shortestSide;

                  final isDesktop = shortestSide >= 600;
                  final isLandscape =
                      constraints.maxWidth > constraints.maxHeight;

                  if (isDesktop) {
                    return _desktopLayout();
                  }

                  if (isLandscape) {
                    return _mobileLandscapeLayout(constraints);
                  }

                  return _mobileLayout();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // BACKGROUND DECORATION
  // ==========================================

  /// Membuat dekorasi lingkaran bercahaya pada background.
  Widget _glowCircle(double size, Color color) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.12),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.15),
              blurRadius: 100,
              spreadRadius: 30,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // DESKTOP / LAPTOP
  // ==========================================

  /// Menampilkan layout desktop dengan proporsi seimbang.
  Widget _desktopLayout() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1300),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 45,
            vertical: 30,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Area logo dan identitas aplikasi.
              Expanded(
                flex: 1,
                child: _mascotSection(isDesktop: true),
              ),

              const SizedBox(width: 55),

              // Area form login.
              Expanded(
                flex: 1,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 540,
                    ),
                    child: _loginSection(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // MOBILE PORTRAIT
  // ==========================================

  /// Menampilkan layout login smartphone posisi portrait.
  Widget _mobileLayout() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 20,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            children: [
              SizedBox(
                height: 330,
                child: _mascotSection(isDesktop: false),
              ),
              const SizedBox(height: 12),
              _loginSection(),
              const SizedBox(height: 25),
              _footer(),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // MOBILE LANDSCAPE
  // ==========================================

  /// Menampilkan layout smartphone posisi landscape.
  Widget _mobileLandscapeLayout(BoxConstraints constraints) {
    return SizedBox.expand(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 36,
              child: Column(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: Image.asset(
                        'assets/images/tanto_tech.png',
                        fit: BoxFit.contain,
                        alignment: Alignment.center,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 55,
                          );
                        },
                      ),
                    ),
                  ),
                  const Text(
                    'TANTO TECH',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Inventaris Lab Komputer',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 8,
                    ),
                  ),
                  const SizedBox(height: 3),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              flex: 64,
              child: _loginSection(compact: true),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // MASCOT AND APPLICATION IDENTITY
  // ==========================================

  /// Menampilkan ilustrasi dan identitas aplikasi.
  Widget _mascotSection({required bool isDesktop}) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Logo dibatasi ukurannya agar proporsional.
          SizedBox(
            width: double.infinity,
            height: isDesktop ? 390 : 250,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.96, end: 1),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) {
                return Transform.scale(
                  scale: scale,
                  child: child,
                );
              },
              child: Image.asset(
                'assets/images/tanto_tech.png',
                fit: BoxFit.contain,
                alignment: Alignment.center,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 120,
                    ),
                  );
                },
              ),
            ),
          ),

          // Identitas aplikasi tepat di bawah logo.
          const SizedBox(height: 8),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'INVENTARIS LABORATORIUM COMPUTER',
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: Colors.white,
                fontSize: isDesktop ? 15 : 10,
                fontWeight: FontWeight.bold,
                letterSpacing: isDesktop ? 1.5 : 1,
              ),
            ),
          ),

          const SizedBox(height: 7),

          Text(
            'Kelola Inventaris Lebih Mudah dan Modern',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: isDesktop ? 14 : 12,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // LOGIN SECTION
  // ==========================================

  /// Membentuk card utama form login.
  Widget _loginSection({bool compact = false}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 6 : 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(
          compact ? 14 : 28,
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.8),
          width: compact ? 1 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.20),
            blurRadius: compact ? 8 : 35,
            offset: Offset(0, compact ? 2 : 15),
          ),
        ],
      ),
      child: compact
          ? SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: _loginContent(compact: true),
      )
          : _loginContent(),
    );
  }

  // ==========================================
  // LOGIN FORM CONTENT
  // ==========================================

  /// Menampilkan komponen input dan tombol login.
  Widget _loginContent({bool compact = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.verified_user_rounded,
          color: const Color(0xFF0756B8),
          size: compact ? 18 : 42,
        ),

        SizedBox(height: compact ? 1 : 10),

        Text(
          'Selamat Datang!',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFF08285D),
            fontSize: compact ? 14 : 27,
            fontWeight: FontWeight.w900,
          ),
        ),

        SizedBox(height: compact ? 1 : 4),

        Text(
          'Silakan login untuk melanjutkan',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.blueGrey,
            fontSize: compact ? 6 : 12,
          ),
        ),

        SizedBox(height: compact ? 3 : 15),

        // Input email pengguna.
        _inputField(
          controller: usernameController,
          label: 'Email Address',
          icon: Icons.email_rounded,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          compact: compact,
        ),

        SizedBox(height: compact ? 3 : 12),

        // Input password dengan fitur tampil/sembunyi.
        _inputField(
          controller: passwordController,
          label: 'Password',
          icon: Icons.lock_rounded,
          obscureText: !isPasswordVisible,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => login(),
          compact: compact,
          suffix: IconButton(
            padding: EdgeInsets.zero,
            constraints: compact
                ? const BoxConstraints(
              minWidth: 32,
              minHeight: 32,
            )
                : null,
            onPressed: () {
              setState(() {
                isPasswordVisible = !isPasswordVisible;
              });
            },
            icon: Icon(
              isPasswordVisible
                  ? Icons.visibility_rounded
                  : Icons.visibility_off_rounded,
              color: const Color(0xFF0756B8),
              size: compact ? 16 : 24,
            ),
          ),
        ),

        SizedBox(height: compact ? 4 : 20),

        // Tombol login dengan indikator proses autentikasi.
        SizedBox(
          height: compact ? 30 : 58,
          child: ElevatedButton(
            onPressed: isAuthenticating ? null : login,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0756D8),
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.blueGrey,
              elevation: compact ? 2 : 5,
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  compact ? 10 : 17,
                ),
              ),
            ),
            child: isAuthenticating
                ? SizedBox(
              width: compact ? 18 : 24,
              height: compact ? 18 : 24,
              child: const CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2.5,
              ),
            )
                : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.login_rounded,
                  size: compact ? 16 : 23,
                ),
                SizedBox(width: compact ? 6 : 12),
                Text(
                  'MASUK',
                  style: TextStyle(
                    fontSize: compact ? 12 : 17,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ),

        SizedBox(height: compact ? 3 : 12),

        Divider(
          color: const Color(0xFFD8E2F2),
          height: compact ? 10 : null,
        ),

        SizedBox(height: compact ? 2 : 10),

        Text(
          'AKSES ADMINISTRATOR',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFF42618B),
            fontSize: compact ? 7 : 11,
            fontWeight: FontWeight.bold,
            letterSpacing: compact ? 1 : 2,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // INPUT FIELD
  // ==========================================

  /// Membentuk input email dan password.
  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    bool obscureText = false,
    Widget? suffix,
    Function(String)? onSubmitted,
    bool compact = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      onSubmitted: onSubmitted,
      style: TextStyle(
        color: const Color(0xFF09295C),
        fontWeight: FontWeight.w600,
        fontSize: compact ? 10 : 16,
      ),
      decoration: InputDecoration(
        isDense: compact,
        constraints: compact
            ? const BoxConstraints(
          minHeight: 32,
          maxHeight: 38,
        )
            : null,
        labelText: label,
        labelStyle: TextStyle(
          color: Colors.blueGrey,
          fontSize: compact ? 8 : 14,
        ),
        prefixIcon: Icon(
          icon,
          color: const Color(0xFF0756B8),
          size: compact ? 14 : 22,
        ),
        prefixIconConstraints: compact
            ? const BoxConstraints(
          minWidth: 34,
          minHeight: 34,
        )
            : null,
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFFF3F7FD),
        contentPadding: EdgeInsets.symmetric(
          vertical: compact ? 1 : 19,
          horizontal: compact ? 4 : 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            compact ? 9 : 16,
          ),
          borderSide: const BorderSide(
            color: Color(0xFFD5E2F4),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            compact ? 9 : 16,
          ),
          borderSide: const BorderSide(
            color: Color(0xFFD5E2F4),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            compact ? 9 : 16,
          ),
          borderSide: const BorderSide(
            color: Color(0xFF0878D8),
            width: 2,
          ),
        ),
      ),
    );
  }

  // ==========================================
  // FOOTER MOBILE PORTRAIT
  // ==========================================

  /// Menampilkan identitas sekolah pada bagian bawah halaman.
  Widget _footer() {
    return const Column(
      children: [
        Text(
          'INVENTARIS LAB',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        SizedBox(height: 2),
        Text(
          'SMA IKIP VETERAN III TAMBAKROMO',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
            letterSpacing: 1,
          ),
        ),
        SizedBox(height: 2),
        Text(
          'Bersama Teknologi, Menuju Sekolah Digital',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
