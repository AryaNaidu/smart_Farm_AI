import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;

  const LoginScreen({super.key, required this.onLoginSuccess});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  bool _isLoading = false;
  bool _isRegistering = false;
  bool _showPassword = false;
  bool _isPhoneLogin = false;
  bool _otpSent = false;

  ConfirmationResult? _confirmationResult;
  String? _verificationId;

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String _friendlyError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password must contain at least 6 characters.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This login method is not enabled in Firebase.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }

  // EMAIL LOGIN AND REGISTRATION

  Future<void> _emailAuthentication() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Please enter email and password.');
      return;
    }

    if (password.length < 6) {
      _showMessage('Password must contain at least 6 characters.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (_isRegistering) {
        final credential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        await credential.user?.sendEmailVerification();

        _showMessage(
          'Account created! Please check your email for verification.',
        );

        if (mounted) {
          setState(() => _isRegistering = false);
        }
      } else {
        await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        widget.onLoginSuccess();
      }
    } on FirebaseAuthException catch (e) {
      _showMessage(_friendlyError(e));
    } catch (e) {
      _showMessage('Something went wrong: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // FORGOT PASSWORD

  Future<void> _forgotPassword() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      _showMessage('Enter your email address first.');
      return;
    }

    try {
      await _auth.sendPasswordResetEmail(email: email);
      _showMessage('Password reset link sent to your email.');
    } on FirebaseAuthException catch (e) {
      _showMessage(_friendlyError(e));
    }
  }

  // PHONE NUMBER AUTHENTICATION

  Future<void> _sendSmsOtp() async {
    final phone = _phoneController.text.trim();

    if (!RegExp(r'^[0-9]{10}$').hasMatch(phone)) {
      _showMessage('Enter a valid 10-digit mobile number.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (kIsWeb) {
        _confirmationResult = await _auth.signInWithPhoneNumber('+91$phone');

        if (!mounted) return;

        setState(() {
          _otpSent = true;
          _isLoading = false;
        });

        _showMessage('SMS OTP requested successfully.');
      } else {
        await _auth.verifyPhoneNumber(
          phoneNumber: '+91$phone',

          verificationCompleted: (PhoneAuthCredential credential) async {
            try {
              await _auth.signInWithCredential(credential);
              widget.onLoginSuccess();
            } catch (e) {
              _showMessage('Phone verification failed.');
            }
          },

          verificationFailed: (FirebaseAuthException e) {
            _showMessage(_friendlyError(e));
            if (mounted) {
              setState(() => _isLoading = false);
            }
          },

          codeSent: (String verificationId, int? resendToken) {
            if (!mounted) return;

            setState(() {
              _verificationId = verificationId;
              _otpSent = true;
              _isLoading = false;
            });

            _showMessage('OTP sent to +91 $phone');
          },

          codeAutoRetrievalTimeout: (String verificationId) {
            _verificationId = verificationId;
          },
        );
      }
    } on FirebaseAuthException catch (e) {
      _showMessage(_friendlyError(e));
      if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      _showMessage('Unable to send OTP: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _verifyOtp() async {
    final otp = _otpController.text.trim();

    if (otp.length != 6) {
      _showMessage('Enter the 6-digit OTP.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (kIsWeb) {
        if (_confirmationResult == null) {
          _showMessage('Please request an OTP first.');
          return;
        }

        await _confirmationResult!.confirm(otp);
      } else {
        if (_verificationId == null) {
          _showMessage('Please request an OTP first.');
          return;
        }

        final credential = PhoneAuthProvider.credential(
          verificationId: _verificationId!,
          smsCode: otp,
        );

        await _auth.signInWithCredential(credential);
      }

      widget.onLoginSuccess();
    } on FirebaseAuthException catch (e) {
      _showMessage(_friendlyError(e));
    } catch (e) {
      _showMessage('OTP verification failed: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // GUEST LOGIN

  Future<void> _guestLogin() async {
    setState(() => _isLoading = true);

    try {
      await _auth.signInAnonymously();
      widget.onLoginSuccess();
    } on FirebaseAuthException catch (e) {
      _showMessage(_friendlyError(e));
    } catch (e) {
      _showMessage('Guest login failed.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // GOOGLE LOGIN - WEB

  Future<void> _googleLogin() async {
    if (!kIsWeb) {
      _showMessage(
        'Google login on Android requires additional Google configuration. '
        'We will configure it next.',
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final provider = GoogleAuthProvider();

      await _auth.signInWithPopup(provider);

      widget.onLoginSuccess();
    } on FirebaseAuthException catch (e) {
      _showMessage(_friendlyError(e));
    } catch (e) {
      _showMessage('Google login failed: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const NetworkImage(
              'https://images.unsplash.com/photo-1500382017468-9049fed747ef?w=1200&q=80',
            ),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withAlpha(100),
              BlendMode.darken,
            ),
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 440),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(50),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.agriculture,
                    size: 60,
                    color: Colors.green.shade800,
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'Smart Farm AI',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade900,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Connect your farm to intelligent AI insights',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),

                  const SizedBox(height: 26),

                  // LOGIN MODE SWITCH
                  Row(
                    children: [
                      Expanded(
                        child: _modeButton('Email Login', !_isPhoneLogin, () {
                          setState(() {
                            _isPhoneLogin = false;
                          });
                        }),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _modeButton('Phone OTP', _isPhoneLogin, () {
                          setState(() {
                            _isPhoneLogin = true;
                            _otpSent = false;
                            _otpController.clear();
                          });
                        }),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  if (!_isPhoneLogin) ...[
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _inputDecoration(
                        'Email Address',
                        Icons.email_outlined,
                      ),
                    ),

                    const SizedBox(height: 14),

                    TextField(
                      controller: _passwordController,
                      obscureText: !_showPassword,
                      decoration:
                          _inputDecoration(
                            'Password',
                            Icons.lock_outline,
                          ).copyWith(
                            suffixIcon: IconButton(
                              icon: Icon(
                                _showPassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () {
                                setState(() {
                                  _showPassword = !_showPassword;
                                });
                              },
                            ),
                          ),
                    ),

                    if (!_isRegistering)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _forgotPassword,
                          child: const Text('Forgot Password?'),
                        ),
                      ),

                    const SizedBox(height: 12),

                    _mainButton(
                      _isRegistering ? 'Create Account' : 'Login',
                      _emailAuthentication,
                    ),

                    const SizedBox(height: 8),

                    TextButton(
                      onPressed: () {
                        setState(() {
                          _isRegistering = !_isRegistering;
                        });
                      },
                      child: Text(
                        _isRegistering
                            ? 'Already have an account? Login'
                            : "Don't have an account? Register",
                      ),
                    ),
                  ] else ...[
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      enabled: !_otpSent,
                      decoration: _inputDecoration(
                        'Mobile Number',
                        Icons.phone_android,
                      ).copyWith(prefixText: '+91 ', counterText: ''),
                    ),

                    const SizedBox(height: 14),

                    if (_otpSent) ...[
                      TextField(
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: _inputDecoration(
                          'Enter 6-digit OTP',
                          Icons.lock_clock,
                        ),
                      ),

                      const SizedBox(height: 14),

                      _mainButton('Verify OTP & Login', _verifyOtp),

                      TextButton(
                        onPressed: () {
                          setState(() {
                            _otpSent = false;
                            _otpController.clear();
                          });
                        },
                        child: const Text('Change Phone Number'),
                      ),
                    ] else ...[
                      _mainButton('Send SMS OTP', _sendSmsOtp),
                    ],
                  ],

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'OR CONTINUE WITH',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),

                  const SizedBox(height: 18),

                  OutlinedButton.icon(
                    onPressed: _isLoading ? null : _googleLogin,
                    icon: const Icon(
                      Icons.g_mobiledata,
                      color: Colors.red,
                      size: 30,
                    ),
                    label: const Text('Continue with Google'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),

                  const SizedBox(height: 12),

                  OutlinedButton.icon(
                    onPressed: _isLoading ? null : _guestLogin,
                    icon: const Icon(Icons.person_outline),
                    label: const Text('Continue as Guest'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (_isLoading)
                    const Center(
                      child: CircularProgressIndicator(color: Colors.green),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _modeButton(String title, bool selected, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: selected
            ? Colors.green.shade800
            : Colors.grey.shade200,
        foregroundColor: selected ? Colors.white : Colors.black87,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(title),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _mainButton(String title, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: _isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green.shade800,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}
