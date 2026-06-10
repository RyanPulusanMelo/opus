import '/homepage.dart';
import 'package:flutter/cupertino.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'signup.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox("database");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box("database");
    return CupertinoApp(
      theme: const CupertinoThemeData(brightness: Brightness.dark),
      debugShowCheckedModeBanner: false,
      home: (box.get("username") != null) ? const Homepage() : const SignupPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final LocalAuthentication auth = LocalAuthentication();
  String msg = "";
  bool hidePassword = true;
  final box = Hive.box("database");
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  bool get biometricsEnabled => box.get("biometrics", defaultValue: false);

  Future<bool> _authenticate() async {
    try {
      final bool can =
          await auth.canCheckBiometrics || await auth.isDeviceSupported();
      if (!can) {
        setState(() => msg = "Biometrics not available on this device.");
        return false;
      }
      final bool result =
      await auth.authenticate(localizedReason: 'Authenticate to continue');
      if (!result) setState(() => msg = "Authentication cancelled.");
      return result;
    } catch (e) {
      setState(() => msg = "Biometric error. Please try again.");
      return false;
    }
  }

  void _signIn() {
    if (_username.text.trim() == box.get("username") &&
        _password.text.trim() == box.get("password")) {
      setState(() => msg = "");
      Navigator.pushReplacement(
          context, CupertinoPageRoute(builder: (_) => const Homepage()));
    } else {
      setState(() => msg = "Invalid username or password.");
    }
  }

  void _showResetConfirm() {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text("Reset All Data"),
        content: const Text(
            "This will permanently delete your account and all local data."),
        actions: [
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              box.delete("username");
              box.delete("password");
              box.delete("biometrics");
              box.delete("todo");
              Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(builder: (_) => const SignupPage()),
                    (_) => false,
              );
            },
            child: const Text("Delete Everything"),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
        ],
      ),
    );
  }

  Future<void> _handleReset() async {
    if (biometricsEnabled) {
      final ok = await _authenticate();
      if (ok) _showResetConfirm();
    } else {
      _showResetConfirm();
    }
  }

  Future<void> _handleBiometricLogin() async {
    final ok = await _authenticate();
    if (ok) {
      Navigator.pushReplacement(
          context, CupertinoPageRoute(builder: (_) => const Homepage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: const Color(0xFF000000),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App name top center
            const SizedBox(height: 32),
            Center(
              child: Column(
                children: [
                  Text(
                    box.get("appname", defaultValue: "OPUS").toString().toUpperCase(),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: CupertinoColors.white,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Create Your Task',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF8E8E93),
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 48),

            // Login title + fields
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Login',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: CupertinoColors.white,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Username
                  CupertinoTextField(
                    controller: _username,
                    placeholder: "Username",
                    placeholderStyle:
                    const TextStyle(color: Color(0xFF48484A), fontSize: 15),
                    style: const TextStyle(
                        color: CupertinoColors.white, fontSize: 15),
                    prefix: const Padding(
                      padding: EdgeInsets.only(left: 12),
                      child: Icon(CupertinoIcons.person,
                          color: Color(0xFF636366), size: 17),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 15),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C1E),
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Password
                  CupertinoTextField(
                    controller: _password,
                    placeholder: "Password",
                    placeholderStyle:
                    const TextStyle(color: Color(0xFF48484A), fontSize: 15),
                    style: const TextStyle(
                        color: CupertinoColors.white, fontSize: 15),
                    obscureText: hidePassword,
                    prefix: const Padding(
                      padding: EdgeInsets.only(left: 12),
                      child: Icon(CupertinoIcons.lock,
                          color: Color(0xFF636366), size: 17),
                    ),
                    suffix: GestureDetector(
                      onTap: () =>
                          setState(() => hidePassword = !hidePassword),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Icon(
                          hidePassword
                              ? CupertinoIcons.eye
                              : CupertinoIcons.eye_slash,
                          color: const Color(0xFF636366),
                          size: 17,
                        ),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 15),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C1E),
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),

                  // Error
                  if (msg.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          CupertinoIcons.exclamationmark_circle_fill,
                          color: CupertinoColors.destructiveRed,
                          size: 13,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            msg,
                            style: const TextStyle(
                              color: CupertinoColors.destructiveRed,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 16),

                  // SIGN IN button — white like the screenshot
                  GestureDetector(
                    onTap: _signIn,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: CupertinoColors.white,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Center(
                        child: Text(
                          'SIGN IN',
                          style: TextStyle(
                            color: CupertinoColors.black,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Biometrics icon below button
                  if (biometricsEnabled) ...[
                    const SizedBox(height: 24),
                    Center(
                      child: GestureDetector(
                        onTap: _handleBiometricLogin,
                        child: const Column(
                          children: [
                            Icon(
                              Icons.fingerprint_rounded,
                              color: Color(0xFF8E8E93),
                              size: 36,
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Login with Biometrics',
                              style: TextStyle(
                                color: Color(0xFF8E8E93),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Reset Data at bottom
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: GestureDetector(
                onTap: _handleReset,
                child: const Text(
                  'Reset Data',
                  style: TextStyle(
                    color: Color(0xFF8E8E93),
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}