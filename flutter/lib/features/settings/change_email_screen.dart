import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tipsy/features/profile/data/profile_notifier.dart';

/// Screen for changing email
class ChangeEmailScreen extends ConsumerStatefulWidget {
  const ChangeEmailScreen({super.key});

  @override
  ConsumerState<ChangeEmailScreen> createState() => _ChangeEmailScreenState();
}

class _ChangeEmailScreenState extends ConsumerState<ChangeEmailScreen> {
  /// Key used to validate and manage the form
  final _formKey = GlobalKey<FormState>();

  /// Controllers for input fields in the form
  final TextEditingController emailController1 = TextEditingController();
  final TextEditingController emailController2 = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    // Manually free controllers from memory
    emailController1.dispose();
    emailController2.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileNotifierProvider);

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
                      "Změna emailu",
                      style: Theme.of(context).textTheme.displayLarge,
                    ),
                  ],
                ),
                Spacer(flex: 2),
                // Current email
                if (profileState.value?.user != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Aktuální email:",
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          profileState.value!.user!.email,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Center(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        spacing: 10,
                        children: [
                          // Input field for new email
                          TextFormField(
                            keyboardType: TextInputType.emailAddress,
                            controller: emailController1,
                            decoration: InputDecoration(
                              labelText: "Nový email",
                            ),
                            validator: (value) {
                              // Rules for new email value
                              if (value == null || value.isEmpty) {
                                return 'Zadejte email';
                              }
                              if (!value.contains('@')) {
                                return 'Neplatný formát';
                              }
                              return null;
                            },
                          ),
                          // Input field for new email confirmation
                          TextFormField(
                            keyboardType: TextInputType.emailAddress,
                            controller: emailController2,
                            decoration: InputDecoration(
                              labelText: "Nový email",
                            ),
                            validator: (value) {
                              // Rules for new email value
                              if (value == null || value.isEmpty) {
                                return 'Zadejte email';
                              }
                              if (value != emailController1.text) {
                                return 'Emaily se neshodují';
                              }
                              return null;
                            },
                          ),
                          // Input field for password
                          TextFormField(
                            obscureText: true,
                            controller: passwordController,
                            decoration: InputDecoration(labelText: "Heslo"),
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
                                    .changeEmail(
                                      emailController1.text,
                                      passwordController.text,
                                    );
                              }
                              FocusManager.instance.primaryFocus?.unfocus();
                            },
                            child: const Text("Změnit email"),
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
