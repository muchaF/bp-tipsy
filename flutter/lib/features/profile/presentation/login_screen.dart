import 'package:flutter/material.dart';
import 'package:tipsy/features/profile/data/profile_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tipsy/features/settings/forgotten_password_screen.dart';
import 'package:tipsy/features/settings/settings_screen.dart';
import 'package:tipsy/widgets/responsive_page.dart';

/// Screen with login and registration form
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  List<bool> selection = [true, false];
  // Login input field controllers
  final TextEditingController loginEmailController = TextEditingController();
  final TextEditingController loginPasswordController = TextEditingController();

  // Registration input field controllers
  final TextEditingController registationEmailController =
      TextEditingController();
  final TextEditingController registationPasswordController1 =
      TextEditingController();
  final TextEditingController registationPasswordController2 =
      TextEditingController();

  /// Keys used to validate and manage the forms
  final _formKeyLogin = GlobalKey<FormState>();
  final _formKeyRegistration = GlobalKey<FormState>();

  @override
  void dispose() {
    // Manually free controller from memory
    loginEmailController.dispose();
    loginPasswordController.dispose();
    registationEmailController.dispose();
    registationPasswordController1.dispose();
    registationPasswordController2.dispose();
    super.dispose();
  }

  // Action for loggin button
  Future<void> loginButtonOnPress() async {
    if (_formKeyLogin.currentState!.validate()) {
      final email = loginEmailController.text;
      final password = loginPasswordController.text;

      await ref.read(profileNotifierProvider.notifier).login(email, password);
    }
  }

  // Action for registration button
  Future<void> regisrationButtonOnPress() async {
    if (_formKeyRegistration.currentState!.validate()) {
      final email = registationEmailController.text;
      final password = registationPasswordController1.text;

      await ref
          .read(profileNotifierProvider.notifier)
          .registration(email, password);
    }
  }

  /// Action for reloading data on screen, used as callback for [ResponsivePage]
  Future<void> pageRefresh() async {
    await ref.read(profileNotifierProvider.notifier).reload();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsivePage(
      onRefresh: pageRefresh,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Spacer(),
                // Button for opening `SettingsScreen` without account managment options
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SettingsScreen()),
                    );
                  },
                  icon: Icon(Icons.reorder, size: 32),
                ),
              ],
            ),
            const Spacer(flex: 2),
            // Button for selecting between login and registration
            ToggleButtons(
              isSelected: selection,
              borderRadius: BorderRadius.circular(12),
              fillColor: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: .15),
              constraints: const BoxConstraints(minHeight: 50, minWidth: 100),
              onPressed: (int index) {
                setState(() {
                  // Toggle logic
                  selection[0] = (index == 0);
                  selection[1] = (index == 1);
                });
              },
              children: const [Text("Přihlášeni"), Text("Registrace")],
            ),
            SizedBox(height: 20),
            // Switch between login and registration forms
            if (selection[0]) login() else registration(),

            const Spacer(flex: 3),
          ],
        ),
      ),
    );
  }

  // Helper widget with login form
  Widget login() {
    return Form(
      key: _formKeyLogin,
      child: Column(
        spacing: 10,
        children: [
          // Input field for email
          TextFormField(
            keyboardType: TextInputType.emailAddress,
            controller: loginEmailController,
            decoration: InputDecoration(labelText: "Email"),
            validator: (value) {
              // Rules for email value
              if (value == null || value.isEmpty) {
                return 'Zadejte email';
              }
              return null;
            },
          ),
          // Input field for password
          TextFormField(
            controller: loginPasswordController,
            obscureText: true,
            decoration: InputDecoration(labelText: "Heslo"),
            validator: (value) {
              // Rules for password value
              if (value == null || value.isEmpty) {
                return 'Zadejte heslo';
              }
              return null;
            },
          ),
          Align(
            alignment: Alignment.topLeft,
            // Text button for account recovery
            child: GestureDetector(
              onTap: () {
                // Opens `ForgottenPasswordScreen`
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ForgottenPasswordScreen(),
                  ),
                );
              },
              child: Text(
                "Zapomenuté heslo",
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
          // Confirm button
          ElevatedButton(
            onPressed: loginButtonOnPress,
            child: const Text("Přihlásit se"),
          ),
        ],
      ),
    );
  }

  // Helper widget with registration form
  Widget registration() {
    return Form(
      key: _formKeyRegistration,
      child: Column(
        spacing: 10,
        children: [
          // Input field for email
          TextFormField(
            keyboardType: TextInputType.emailAddress,
            controller: registationEmailController,
            decoration: InputDecoration(labelText: "Email"),
            validator: (value) {
              // Rules for email value
              if (value == null || value.isEmpty) {
                return 'Zadejte email';
              }
              if (!value.contains('@')) {
                return 'Neplatný formát';
              }
              return null;
            },
          ),
          // Input field for password
          TextFormField(
            controller: registationPasswordController1,
            obscureText: true,
            decoration: InputDecoration(labelText: "Heslo"),
            validator: (value) {
              // Rules for password value
              if (value == null || value.isEmpty) {
                return 'Zadejte heslo';
              }
              if (value.length < 6) {
                return 'Heslo musí být alespoň 6 znaků dlouhé';
              }
              return null;
            },
          ),
          // Input field for password confirmation
          TextFormField(
            controller: registationPasswordController2,
            obscureText: true,
            decoration: InputDecoration(labelText: "Heslo"),
            validator: (value) {
              // Rules for password value
              if (value == null || value.isEmpty) {
                return 'Zadejte heslo';
              }
              if (value != registationPasswordController1.text) {
                return 'Hesla se neshodují';
              }
              return null;
            },
          ),
          // Confirm button
          ElevatedButton(
            onPressed: regisrationButtonOnPress,
            child: const Text("Registrovat se"),
          ),
        ],
      ),
    );
  }
}
