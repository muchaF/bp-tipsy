import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tipsy/features/profile/data/profile_notifier.dart';

/// Screen for reseting password with email
class ForgottenPasswordScreen extends ConsumerStatefulWidget {
  const ForgottenPasswordScreen({super.key});

  @override
  ConsumerState<ForgottenPasswordScreen> createState() =>
      _ForgottenPasswordScreenState();
}

class _ForgottenPasswordScreenState
    extends ConsumerState<ForgottenPasswordScreen> {
  /// Key used to validate and manage the form
  final _formKey = GlobalKey<FormState>();

  /// Controller for email input field
  final TextEditingController emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose(); // Manually free controller from memory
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
                      "Obnova hesla",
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
                          // Input field for email
                          TextFormField(
                            keyboardType: TextInputType.emailAddress,
                            controller: emailController,
                            decoration: InputDecoration(
                              labelText: "Emailová adresa",
                            ),

                            /// Rules for email value
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Zadejte email';
                              }
                              if (!value.contains('@')) {
                                return 'Neplatný formát';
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
                                    .passwordReset(emailController.text);
                              }
                              FocusManager.instance.primaryFocus?.unfocus();
                            },
                            child: const Text("Obnovit heslo"),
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
