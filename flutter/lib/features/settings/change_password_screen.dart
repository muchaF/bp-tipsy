import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tipsy/features/profile/data/profile_notifier.dart';

/// Screen for changing password
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePassworScreenState();
}

class _ChangePassworScreenState extends ConsumerState<ChangePasswordScreen> {
  /// Key used to validate and manage the form
  final _formKey = GlobalKey<FormState>();

  /// Controllers for input fields in the form
  final TextEditingController newPasswordController1 = TextEditingController();
  final TextEditingController newPasswordController2 = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    // Manually free controllers from memory
    newPasswordController1.dispose();
    newPasswordController2.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Screen is wrapped in `GestureDetector` to close keyboard
    // by clicking non-interactive widget.
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Row(
                  children: [
                    // Button for leaving the screen
                    IconButton(
                      icon: Icon(Icons.arrow_back_ios_new),
                      onPressed: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                          FocusManager.instance.primaryFocus?.unfocus();
                        }
                      },
                    ),
                    // Screen title
                    Text(
                      "Změna hesla",
                      style: Theme.of(context).textTheme.displayLarge,
                    ),
                  ],
                ),
                Spacer(flex: 2),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Center(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        spacing: 10,
                        children: [
                          // Input field for current passowrd
                          TextFormField(
                            obscureText: true,
                            controller: newPasswordController1,
                            decoration: InputDecoration(
                              labelText: "Nové heslo",
                            ),
                            validator: (value) {
                              // Rules for current password value
                              if (value == null || value.isEmpty) {
                                return 'Zadejte nové heslo';
                              }
                              if (value.length < 6) {
                                return 'Heslo musí být alesponň 6 znaků dlouhé';
                              }
                              return null;
                            },
                          ),
                          // Input field for new passowrd
                          TextFormField(
                            obscureText: true,
                            controller: newPasswordController2,
                            decoration: InputDecoration(
                              labelText: "Nové heslo",
                            ),
                            validator: (value) {
                              // Rules for password value
                              if (value == null || value.isEmpty) {
                                return 'Zadejte nové heslo';
                              }
                              if (value != newPasswordController1.text) {
                                return 'Hesla se neshodují';
                              }
                              return null;
                            },
                          ),
                          // Input field for new passowrd confirmaion
                          TextFormField(
                            obscureText: true,
                            controller: passwordController,
                            decoration: InputDecoration(
                              labelText: "Aktuální heslo",
                            ),
                            validator: (value) {
                              // Rules for password value
                              if (value == null || value.isEmpty) {
                                return 'Zadejte heslo';
                              }
                              return null;
                            },
                          ),
                          // Confirm button
                          ElevatedButton(
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                ref
                                    .read(profileNotifierProvider.notifier)
                                    .changePassword(
                                      newPasswordController1.text,
                                      passwordController.text,
                                    );
                              }
                              FocusManager.instance.primaryFocus?.unfocus();
                            },
                            child: const Text("Změnit heslo"),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Spacer(flex: 3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
