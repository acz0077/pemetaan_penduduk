import 'package:flutter/material.dart';
import 'package:pemetaan_kelurahan/home_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PhoneAuthScreen extends StatefulWidget {
  const PhoneAuthScreen({super.key});

  @override
  State<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends State<PhoneAuthScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _otpSent = false;
  String? errorMessage;

  final SupabaseClient supabase = Supabase.instance.client;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _sendOTP() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _isLoading = true;
      errorMessage = null;
    });

    try {
      final phone = _phoneController.text.trim();

      await supabase.auth.signInWithOtp(phone: phone);

      setState(() {
        _otpSent = true;
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('OTP sent successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on AuthException catch (e) {
      setState(() {
        _isLoading = false;
        errorMessage = e.message;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        errorMessage = 'An unexpected error occurred. Please try again.';
      });
    }
  }

  Future<void> _verifyOTP() async {
    if (_otpController.text.isEmpty) {
      setState(() {
        errorMessage = 'Please enter the OTP';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      errorMessage = null;
    });

    try {
      final phone = _phoneController.text.trim();
      final otp = _otpController.text.trim();

      final response = await supabase.auth.verifyOTP(
        phone: phone,
        token: otp,
        type: OtpType.sms,
      );

      if (response.session != null) {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => HomeScreen(userId: response.user?.id ?? ''),
            ),
          );
        }
      }
    } on AuthException catch (e) {
      setState(() {
        _isLoading = false;
        errorMessage = e.message;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        errorMessage = 'Failed to verify OTP. Please try again.';
      });
    }
  }

  void _resetForm() {
    setState(() {
      _otpSent = false;
      _isLoading = false;
      errorMessage = null;
      _phoneController.clear();
      _otpController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Phone OTP Auth')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                Icons.phone_android,
                size: 80,
                color: Theme.of(context).primaryColor,
              ),
              SizedBox(height: 32),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                enabled: !_otpSent,

                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  hintText: '+16592007040',
                  border: OutlineInputBorder(),
                  helperText: 'Enter your phone number to receive OTP',
                ),

                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your phone number';
                  }
                  return null;
                },
              ),

              if (_otpSent) ...[
                SizedBox(height: 16),

                TextFormField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: InputDecoration(
                    labelText: 'OTP',
                    hintText: 'ENter the OTP',
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 16),
              ],

              if (errorMessage != null) ...[
                Text(errorMessage!, style: const TextStyle(color: Colors.red)),
                SizedBox(height: 16),
              ],

              ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : _otpSent
                    ? _verifyOTP
                    : _sendOTP,
                child: _isLoading
                    ? CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      )
                    : Text(_otpSent ? 'Verify OTP' : 'Send OTP'),
              ),

              if (_otpSent) ...[
                TextButton(
                  onPressed: _isLoading ? null : _resetForm,
                  child: Text('Change Phone Number'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
