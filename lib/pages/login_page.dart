
import 'package:flutter/material.dart';
import 'package:rive/rive.dart';

import 'dashboard_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool isPasswordVisible = false;
  bool isLoading = true;
  String? animationError;

  File? _riveFile;
  RiveWidgetController? _riveController;

  TriggerInput? success;
  TriggerInput? fail;
  BooleanInput? glassesOn;
  BooleanInput? check;
  NumberInput? look;

  @override
  void initState() {
    super.initState();
    loadRiveAnimation();
  }

  Future<void> loadRiveAnimation() async {
    try {
      final file = await File.asset(
        'assets/animations/man_login.riv',
        riveFactory: Factory.rive,
      );

      if (file == null) {
        throw Exception('File man_login.riv gagal dimuat');
      }

      final controller = RiveWidgetController(
        file,
        stateMachineSelector:
        StateMachineSelector.byName('State Machine 1'),
      );

      final stateMachine = controller.stateMachine;

      success = stateMachine.trigger('sucess');
      fail = stateMachine.trigger('fail');
      glassesOn = stateMachine.boolean('glasses_on');
      check = stateMachine.boolean('Check');
      look = stateMachine.number('look');

      if (!mounted) {
        controller.dispose();
        file.dispose();
        return;
      }

      setState(() {
        _riveFile = file;
        _riveController = controller;
        isLoading = false;
      });
    } catch (e, stackTrace) {
      debugPrint('ERROR RIVE: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        animationError = e.toString();
        isLoading = false;
      });
    }
  }

  void handleUsernameFocus() {
    check?.value = true;
    glassesOn?.value = false;
  }

  void handlePasswordFocus() {
    check?.value = false;
    glassesOn?.value = true;
    look?.value = 0;
  }

  void moveEyeTrack(String value) {
    look?.value = value.length.toDouble();
  }

  void login() {
    check?.value = false;
    glassesOn?.value = false;

    // Login sementara menggunakan akun lokal.
    // Nanti diganti dengan Firebase Authentication.
    if (usernameController.text.trim() == 'admin' &&
        passwordController.text == '12345') {
      success?.fire();

      Future.delayed(const Duration(milliseconds: 700), () {
        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const DashboardPage(),
          ),
        );
      });
    } else {
      fail?.fire();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Username atau password salah'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();

    success?.dispose();
    fail?.dispose();
    glassesOn?.dispose();
    check?.dispose();
    look?.dispose();

    _riveController?.dispose();
    _riveFile?.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Inventaris Lab Komputer'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 230,
                    width: double.infinity,
                    child: isLoading
                        ? const Center(
                      child: CircularProgressIndicator(
                        color: Colors.green,
                      ),
                    )
                        : animationError != null
                        ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          'Gagal memuat Rive:\n$animationError',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    )
                        : _riveController != null
                        ? RiveWidget(
                      controller: _riveController!,
                      fit: Fit.contain,
                    )
                        : const SizedBox.shrink(),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'INVENTARIS LAB KOMPUTER',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Text(
                    'SMA IKIP VETERAN III TAMBAKROMO',
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 30),

                  TextField(
                    controller: usernameController,
                    onTap: handleUsernameFocus,
                    onChanged: moveEyeTrack,
                    keyboardType: TextInputType.text,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: passwordController,
                    onTap: handlePasswordFocus,
                    obscureText: !isPasswordVisible,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(
                          isPasswordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            isPasswordVisible = !isPasswordVisible;
                          });
                        },
                      ),
                    ),
                    onSubmitted: (_) => login(),
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                      ),
                      child: const Text(
                        'LOGIN',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
