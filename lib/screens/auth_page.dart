import 'package:flutter/material.dart';
import '../widgets/app_colors.dart';

// Log in and sign up share one screen. The link at the bottom switches between them.
class AuthPage extends StatefulWidget {
  final String? Function(String email, String password) onLogIn;
  final String? Function(String name, String email, String password)
      onSignUp;

  const AuthPage({
    super.key,
    required this.onLogIn,
    required this.onSignUp,
  });

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  bool isLogin = true;
  bool hidePassword = true;
  String? errorMessage;

  void submit() {
    if (!formKey.currentState!.validate()) return;

    final String? error = isLogin
        ? widget.onLogIn(emailController.text, passwordController.text)
        : widget.onSignUp(
            nameController.text,
            emailController.text,
            passwordController.text,
          );

    if (error != null) {
      setState(() => errorMessage = error);
    }
  }

  void switchMode() {
    setState(() {
      isLogin = !isLogin;
      errorMessage = null;
      passwordController.clear();
      confirmController.clear();
    });
    formKey.currentState?.reset();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  Widget passwordToggle() {
    return IconButton(
      onPressed: () => setState(() => hidePassword = !hidePassword),
      icon: Icon(
        hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        size: 20,
      ),
      color: AppColors.subText(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mainText = AppColors.mainText(context);
    final subText = AppColors.subText(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.card(context),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 14,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'To-Do List',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isLogin
                            ? 'Log in to your account'
                            : 'Create a new account',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: subText),
                      ),

                      const SizedBox(height: 22),

                      if (!isLogin) ...[
                        TextFormField(
                          controller: nameController,
                          textCapitalization: TextCapitalization.words,
                          style: TextStyle(color: mainText),
                          decoration: AppColors.inputDecoration(
                            context,
                            label: 'Full name',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Enter your name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                      ],

                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: TextStyle(color: mainText),
                        decoration: AppColors.inputDecoration(
                          context,
                          label: 'Email',
                        ),
                        validator: (value) {
                          final email = value?.trim() ?? '';
                          if (email.isEmpty) return 'Enter your email';
                          if (!email.contains('@') || !email.contains('.')) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      TextFormField(
                        controller: passwordController,
                        obscureText: hidePassword,
                        style: TextStyle(color: mainText),
                        onFieldSubmitted: (_) {
                          if (isLogin) submit();
                        },
                        decoration: AppColors.inputDecoration(
                          context,
                          label: 'Password',
                          suffixIcon: passwordToggle(),
                        ),
                        validator: (value) {
                          final password = value ?? '';
                          if (password.isEmpty) return 'Enter your password';
                          if (!isLogin && password.length < 6) {
                            return 'Use at least 6 characters';
                          }
                          return null;
                        },
                      ),

                      if (!isLogin) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: confirmController,
                          obscureText: hidePassword,
                          style: TextStyle(color: mainText),
                          onFieldSubmitted: (_) => submit(),
                          decoration: AppColors.inputDecoration(
                            context,
                            label: 'Confirm password',
                          ),
                          validator: (value) {
                            if (value != passwordController.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),
                      ],

                      if (errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFD64545),
                            fontSize: 13,
                          ),
                        ),
                      ],

                      const SizedBox(height: 18),

                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.white,
                            elevation: 3,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            isLogin ? 'Log In' : 'Sign Up',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isLogin
                                ? "Don't have an account?"
                                : 'Already have an account?',
                            style: TextStyle(color: subText),
                          ),
                          TextButton(
                            onPressed: switchMode,
                            child: Text(isLogin ? 'Sign up' : 'Log in'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}