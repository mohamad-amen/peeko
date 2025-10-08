import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:peeko/core/app_router.dart';
import 'package:peeko/core/service_locator.dart';
import 'package:peeko/core/services/api_service.dart';
import 'package:peeko/core/services/local_storage_service.dart';
import 'package:peeko/features/auth/services/auth_service.dart';
import 'package:peeko/features/auth/utils/validator.dart';
import 'package:go_router/go_router.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => AuthPageState();
}

class AuthPageState extends State<AuthPage> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController credentialController = TextEditingController();

  final FocusNode emailNode = FocusNode();
  final FocusNode passwordNode = FocusNode();

  GlobalKey<FormState> usernameKey = GlobalKey<FormState>();
  GlobalKey<FormState> emailKey = GlobalKey<FormState>();
  GlobalKey<FormState> passwordKey = GlobalKey<FormState>();

  bool isRegisterMode = true;
  bool isLoading = false;
  bool obscurePassword = true;

  void toggleRegisterMode() async {
    if (isLoading) return;

    setState(() {
      isRegisterMode = !isRegisterMode;
    });

    String username = usernameController.text;
    String email = emailController.text;

    if (isRegisterMode && (username != '' || email != '')) {
      WidgetsBinding.instance.addPostFrameCallback(
        (timeStamp) {
          if (username != '') usernameKey.currentState!.validate();
          if (email != '') emailKey.currentState!.validate();
        },
      );
    }
  }

  Future<void> submitForm() async {
    if (isRegisterMode) {
      usernameKey.currentState!.validate();
      emailKey.currentState!.validate();
    }
    passwordKey.currentState!.validate();

    String username = usernameController.text.trim();
    String email = emailController.text.trim();
    String password = passwordController.text.trim();
    String credential = credentialController.text.trim();

    if (isRegisterMode) {
      if (Validator.username(username) != null ||
          Validator.email(email) != null ||
          Validator.password(password) != null) {
        return;
      }
    } else {
      if (Validator.password(password) != null) return;
    }

    FocusScope.of(context).unfocus();

    Map response;

    setState(() {
      isLoading = true;
    });

    if (isRegisterMode) {
      response = await getIt<APIService>().register(username, email, password);
    } else {
      response = await getIt<APIService>().signin(credential, password);
    }

    setState(() {
      isLoading = false;
    });

    if (!response['success'] && mounted) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Center(child: Text('Error')),
            content: Center(
              heightFactor: 1,
              child: SelectableText(response['error']),
            ),
            actions: [
              Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('ok'),
                ),
              )
            ],
          );
        },
      );
      log(response.toString());
      return;
    }

    bool isActivated = response['userDocument']['activation']['activated'];
    if ((isRegisterMode || !isActivated) && mounted) {
      context.push(Routes.activationPage, extra: {'userDataResponse': response});
      return;
    }

    await getIt<AuthService>().signInLocally(token: response['token']);
    await getIt<LocalStorageService>().saveData(response['userDocument']);

    if (mounted) {
      context.go(Routes.videoFeedPage);
    }
  }

  @override
  Widget build(BuildContext context) {
    const enabled = OutlineInputBorder(
      borderSide: BorderSide(color: Colors.grey),
    );

    const focused = OutlineInputBorder(
      borderSide: BorderSide(color: Colors.purpleAccent),
    );

    OutlineInputBorder errorBorder = OutlineInputBorder(
      borderSide: BorderSide(color: Colors.red[300]!),
    );

    IconButton obscureButton = IconButton(
      onPressed: () => setState(() => obscurePassword = !obscurePassword),
      icon: obscurePassword
          ? const Icon(Icons.visibility_outlined)
          : const Icon(Icons.visibility_off_outlined),
    );

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(isRegisterMode ? 'Register' : 'Signin'),
          centerTitle: true,
          leading: IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(15),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 50),
                Image.asset(
                  'assets/peeko icon.png',
                  height: 100,
                  width: 100,
                ),
                const SizedBox(height: 50),
                Visibility(
                  visible: isRegisterMode,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 5, 0, 0),
                    child: Form(
                      key: usernameKey,
                      child: TextFormField(
                        controller: usernameController,
                        decoration: InputDecoration(
                          labelText: 'Username',
                          enabledBorder: enabled,
                          focusedBorder: focused,
                          errorBorder: errorBorder,
                          focusedErrorBorder: errorBorder,
                          errorMaxLines: 2,
                        ),
                        validator: (text) => Validator.username(text!),
                        onFieldSubmitted: (text) {
                          FocusScope.of(context).requestFocus(emailNode);
                        },
                        onChanged: (value) => usernameKey.currentState!.validate(),
                      ),
                    ),
                  ),
                ),
                Visibility(
                  visible: isRegisterMode,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
                    child: Form(
                      key: emailKey,
                      child: TextFormField(
                        controller: emailController,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          enabledBorder: enabled,
                          focusedBorder: focused,
                          errorBorder: errorBorder,
                          focusedErrorBorder: errorBorder,
                        ),
                        keyboardType: TextInputType.emailAddress,
                        focusNode: emailNode,
                        validator: (text) => Validator.email(text!),
                        onFieldSubmitted: (text) {
                          FocusScope.of(context).requestFocus(passwordNode);
                        },
                        onChanged: (value) => emailKey.currentState!.validate(),
                      ),
                    ),
                  ),
                ),
                Visibility(
                  visible: !isRegisterMode,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
                    child: TextFormField(
                      controller: credentialController,
                      decoration: const InputDecoration(
                        labelText: 'Email or Username',
                        enabledBorder: enabled,
                        focusedBorder: focused,
                      ),
                      onFieldSubmitted: (text) {
                        FocusScope.of(context).requestFocus(passwordNode);
                      },
                    ),
                  ),
                ),
                Form(
                  key: passwordKey,
                  child: TextFormField(
                    controller: passwordController,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      enabledBorder: enabled,
                      focusedBorder: focused,
                      errorBorder: errorBorder,
                      focusedErrorBorder: errorBorder,
                      suffixIcon: obscureButton,
                    ),
                    obscureText: obscurePassword,
                    focusNode: passwordNode,
                    validator: (text) => Validator.password(text!),
                    onFieldSubmitted: (text) => submitForm(),
                    onChanged: (value) => passwordKey.currentState!.validate(),
                  ),
                ),
                const SizedBox(height: 15),
                ElevatedButton.icon(
                  onPressed: () async {
                    if (isLoading) return;
                    await submitForm();
                  },
                  style: ButtonStyle(
                    backgroundColor: isLoading ? WidgetStateProperty.all(Colors.grey) : null,
                  ),
                  icon: isLoading
                      ? const SizedBox(
                          height: 15,
                          width: 15,
                          child: CircularProgressIndicator(),
                        )
                      : const SizedBox(),
                  label: Text(isRegisterMode ? 'Register' : 'Signin'),
                ),
                const SizedBox(height: 5),
                const Text('or'),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isRegisterMode ? 'Already have an account?' : "Don't have an account?",
                    ),
                    TextButton(
                      onPressed: toggleRegisterMode,
                      child: Text(isRegisterMode ? 'Sign In' : 'Register'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailNode.dispose();
    passwordNode.dispose();
    super.dispose();
  }
}
