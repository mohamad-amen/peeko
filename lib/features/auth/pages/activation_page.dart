import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:peeko/core/app_router.dart';
import 'package:peeko/core/service_locator.dart';
import 'package:peeko/core/services/api_service.dart';
import 'package:peeko/core/services/local_storage_service.dart';
import 'package:peeko/features/auth/services/auth_service.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';

class ActivationPage extends StatefulWidget {
  const ActivationPage({super.key, required this.userDataResponse});

  final Map userDataResponse;

  @override
  State<ActivationPage> createState() => _ActivationPageState();
}

class _ActivationPageState extends State<ActivationPage> {
  TextEditingController pinController = TextEditingController();
  bool isIncorrectCode = false;
  bool isRequesting = false;
  int attemptsLeft = 5;

  TextStyle incorrectCardTextStyle = const TextStyle(
    fontSize: 19,
    color: Colors.red,
    fontWeight: FontWeight.bold,
  );

  TextStyle specialTextStyle =
      const TextStyle(fontWeight: FontWeight.bold, color: Colors.purpleAccent);

  final BoxDecoration defaultBoxDecoration = BoxDecoration(
    color: Colors.transparent,
    border: Border.all(color: Colors.grey),
    borderRadius: BorderRadius.circular(10),
  );

  void submitCode(String code) async {
    String token = 'Bearer ${widget.userDataResponse['token']}';

    setState(() {
      isRequesting = true;
      isIncorrectCode = false;
    });

    Map activationResponse = await getIt<APIService>().activateAccount(
      activationCode: code,
      token: token,
    );

    if (!activationResponse['success']) {
      if (activationResponse['error'] == 'Incorrect activation code') {
        setState(() {
          isRequesting = false;
          isIncorrectCode = true;
          attemptsLeft = activationResponse['attemptsLeft'];
        });
      } else {
        setState(() {
          isRequesting = false;
        });

        if (mounted) {
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: const Center(child: Text('Error')),
                content: Center(
                  heightFactor: 1,
                  child: SelectableText(activationResponse['error']),
                ),
                actions: [
                  Center(
                    child: ElevatedButton(
                      onPressed: () => context.pop(),
                      child: const Text('ok'),
                    ),
                  )
                ],
              );
            },
          );
        }
      }
      return;
    }

    setState(() {
      isRequesting = false;
    });

    await getIt<AuthService>().signInLocally(token: widget.userDataResponse['token']);
    await getIt<LocalStorageService>().saveData(widget.userDataResponse['userDocument']);

    if (mounted) context.go(Routes.videoFeedPage);
  }

  @override
  Widget build(BuildContext context) {
    final Widget text = RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: const TextStyle(fontSize: 17),
        children: [
          const TextSpan(text: 'Welcome to Peeko '),
          TextSpan(
            text: widget.userDataResponse['userDocument']['username'],
            style: specialTextStyle,
          ),
          const TextSpan(text: '!\n\n'),
          const TextSpan(
            text: 'To continue, you need to activate your account. '
                'An activation code has been sent to your email address ',
          ),
          TextSpan(
            text: widget.userDataResponse['userDocument']['email'],
            style: specialTextStyle,
          ),
          const TextSpan(text: '.\n\n'),
          const TextSpan(
            text: 'Please note that you have 10 minutes and 5 attempts to activate your account.',
          )
        ],
      ),
    );

    final PinTheme defaultPinTheme = PinTheme(
      height: 60,
      width: 56,
      decoration: defaultBoxDecoration,
      textStyle: const TextStyle(fontSize: 30),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Email Activation'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: SingleChildScrollView(
          child: Column(
            children: [
              text,
              const SizedBox(height: 30),
              SizedBox(
                height: 70,
                child: Pinput(
                  length: 6,
                  showCursor: false,
                  controller: pinController,
                  onSubmitted: (code) => submitCode(code),
                  onCompleted: (code) => submitCode(code),
                  onClipboardFound: (clipboardData) {
                    if (RegExp(r'^\d{6}$').hasMatch(clipboardData.trim())) {
                      pinController.setText(clipboardData.trim());
                    }
                  },
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  defaultPinTheme: defaultPinTheme,
                  focusedPinTheme: defaultPinTheme.copyWith(
                    height: 70,
                    decoration: defaultBoxDecoration.copyWith(
                      border: Border.all(color: Colors.purpleAccent),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Visibility(
                visible: isRequesting,
                child: const CircularProgressIndicator(),
              ),
              Visibility(
                visible: isIncorrectCode,
                child: Card(
                  color: Colors.red[100],
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      children: [
                        Text(
                          'Incorrect Activation Code',
                          style: incorrectCardTextStyle,
                        ),
                        Text(
                          'you have $attemptsLeft attempts left',
                          style: incorrectCardTextStyle.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
