import 'package:canteenapp/data_models/user_model.dart';
import 'package:canteenapp/main.dart';
import 'package:canteenapp/screens/use/profile_screen.dart';
import 'package:canteenapp/utils/colors_app.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:canteenapp/providers/auth_provider.dart';
import 'dart:developer';
import 'package:canteenapp/widgets/loading/loading.dart';

import 'package:url_launcher/url_launcher.dart';

class AgreementController extends ValueNotifier<bool> {
  AgreementController([bool initial = false]) : super(initial);
  void toggle() => value = !value;
}

class AgreementTick extends StatelessWidget {
  final AgreementController controller;
  const AgreementTick({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: controller,
      builder: (_, agreed, __) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Checkbox(
            value: agreed,
            onChanged: (v) => controller.value = v ?? false,
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 14,
                  fontVariations: <FontVariation>[FontVariation('wght', 500)],
                  fontFamily: 'Satoshi',
                  color: AppColors.bodyText,
                ),
                children: [
                  const TextSpan(text: 'I agree to the '),
                  TextSpan(
                    text: 'Terms',
                    style: const TextStyle(color: Colors.blue),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            transitionDuration: Duration(milliseconds: 300),
                            pageBuilder: (_, __, ___) => IFramePage(
                              url: "https://www.neumind.in/terms",
                              title: "Terms",
                            ),
                            transitionsBuilder: (_, animation, __, child) {
                              final offsetAnimation = Tween<Offset>(
                                begin: Offset(1.0, 0.0),
                                end: Offset.zero,
                              ).animate(animation);
                              return SlideTransition(
                                position: offsetAnimation,
                                child: child,
                              );
                            },
                          ),
                        );
                      },
                  ),
                  const TextSpan(text: ' and '),
                  TextSpan(
                    text: 'Privacy Policy',
                    style: const TextStyle(color: Colors.blue),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            transitionDuration: Duration(milliseconds: 300),
                            pageBuilder: (_, __, ___) => IFramePage(
                              url: "https://www.neumind.in/privacy",
                              title: "Privacy Policy",
                            ),
                            transitionsBuilder: (_, animation, __, child) {
                              final offsetAnimation = Tween<Offset>(
                                begin: Offset(1.0, 0.0),
                                end: Offset.zero,
                              ).animate(animation);
                              return SlideTransition(
                                position: offsetAnimation,
                                child: child,
                              );
                            },
                          ),
                        );
                      },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final PageController _pageController = PageController();

  late AgreementController controller;

  // State variables for form data (managed by controllers or direct state for dropdowns/date)
  String _email = '';
  String _name = '';
  String _phone = '';
  DateTime? _dob;
  String? _gender;
  String? _college;
  String? _canteen;
  String _otp = '';

  // Controllers for text fields
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  // Form keys for validation
  final GlobalKey<FormState> _emailFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _detailsFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _selectionFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _otpFormKey = GlobalKey<FormState>();

  // Flag to ensure initial OTP sending attempt happens only once per OTP page visit
  bool _otpInitialSendAttempted = false;

  // Mock data for dropdowns (consider fetching these from API in AuthProvider)
  final List<String> _genders = ['Male', 'Female', 'Other'];

  // --- UI Styling ---
  final InputDecoration _inputDecoration = InputDecoration(
    filled: true,
    fillColor: AppColors.surfaceTheme,
    isDense: false,
    hintStyle: TextStyle(
      color: AppColors.hintText, // set your desired hint color
      fontSize: 14, // optional
      fontFamily: 'Satoshi', // optional, to match your style
    ),
    disabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.surfaceBorder, width: 2),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.surfaceBorder, width: 2),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Colors.blue, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(
        color: Colors.red,
        width: 2,
      ), // Changed error border color
    ),
    focusedErrorBorder: OutlineInputBorder(
      // Added focused error border
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Colors.red, width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
  );

  final TextStyle _inputTextStyle = const TextStyle(
    fontSize: 14,
    fontVariations: <FontVariation>[FontVariation('wght', 500)],
    color: AppColors.buttonText,
    fontFamily: 'Satoshi',
  );

  final TextStyle _buttonTextStyle = const TextStyle(
    fontSize: 20,
    fontVariations: <FontVariation>[FontVariation('wght', 400)],
    fontFamily: 'Satoshi',
    color: Color.fromARGB(255, 255, 255, 255),
  );
  // --- End UI Styling ---

  @override
  void initState() {
    super.initState();
    _emailController.addListener(() => _email = _emailController.text.trim());
    _nameController.addListener(() => _name = _nameController.text.trim());
    _phoneController.addListener(() => _phone = _phoneController.text.trim());
    _otpController.addListener(() => _otp = _otpController.text.trim());

    _pageController.addListener(_handlePageChange);

    controller = AgreementController(false); // start unchecked
  }

  // Handle page changes to send OTP when navigating to the OTP page
  void _handlePageChange() {
    final currentPageIndex = _pageController.page?.round();
    if (currentPageIndex == 1 && !_otpInitialSendAttempted && mounted) {
      _sendOtpForAuthFlow();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _nameController.dispose();
    _otpController.dispose();
    _dobController.dispose();
    controller.dispose();
    super.dispose();
  }

  // --- Navigation Logic ---

  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.decelerate,
    );
  }

  void _previousPage() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
    );
  }

  // Helper to show snackbar
  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              fontSize: 14,
              fontVariations: <FontVariation>[FontVariation('wght', 500)],
              color: Color.fromARGB(255, 255, 255, 255),
              fontFamily: 'Satoshi',
            ),
          ),
          backgroundColor: Colors.black87,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
          ),
          margin: EdgeInsets.all(16),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  // Generic button widget
  Widget _getButton(
    String label,
    Future<void> Function() action, {
    bool disabled = false,
  }) {
    return Material(
      color: !disabled ? AppColors.surfaceTheme : Colors.black12,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: !disabled ? action : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [Text(label, style: _buttonTextStyle)],
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.surfaceDisabled, width: 0.5),
          ),
        ),
      ),
    );
  }

  // --- Step-specific Actions ---

  // This function sends the OTP when the OTP page is reached or resend is triggered.
  Future<void> _sendOtpForAuthFlow() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    log(
      "User logged in ------------------------------- hello bruhh -------------------------------",
    );

    final message = !_otpInitialSendAttempted
        ? 'OTP Sent'
        : 'Resending the OTP';

    setState(() {
      _otpInitialSendAttempted = true; // Mark as attempted
    });

    // Only attempt to send OTP if not already attempted for this visit
    if (_email != '') {
      final otpSendResult = await authProvider.requestOTP(_email);
      if (mounted) {
        if (!otpSendResult['success']) {
          _showSnackBar("OTP not sent, check your internet");
        }

        _showSnackBar(
          !otpSendResult['message'].toString().contains("limit")
              ? message
              : ('Please try again later, OTP limit exceeded'),
        );
      }
    }
  }

  Future<void> _handleEmailSubmit(AuthProvider authProvider) async {
    if (_emailFormKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();

      _nextPage();
    }
  }

  Future<void> _handleOtpSubmit(AuthProvider authProvider) async {
    if (_otpFormKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();

      final result = await authProvider.verifyOtpAndProceed(_otp);

      if (result['success']) {
        if (result['new_user'] == true) {
          _nextPage();
        } else {
          // Existing user, login successful. AuthWrapper will handle navigation.
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const AppEntryPoint()),
            (route) => false,
          );
          print('Login successful for existing user. Navigating to home.');
        }
      } else {
        _showSnackBar(authProvider.errorMessage ?? 'OTP verification failed.');
      }
    }
  }

  Future<void> _handleDetailsSubmit(AuthProvider authProvider) async {
    if (_detailsFormKey.currentState?.validate() ?? false) {
      // if (_dob == null) {
      //   _showSnackBar('Please select your Date of Birth.');
      //   return;
      // }
      // if (_gender == null) {
      //   _showSnackBar('Please select your Gender.');
      //   return;
      // }
      FocusScope.of(context).unfocus();

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.fetchColleges();

      _nextPage();
    }
  }

  Future<void> _handleSelectionSubmit(AuthProvider authProvider) async {
    if (_selectionFormKey.currentState?.validate() ?? false) {
      if (_college == null) {
        _showSnackBar('Please select your College.');
        return;
      }
      if (_canteen == null) {
        _showSnackBar('Please select your Hostel.');
        return;
      }
      FocusScope.of(context).unfocus();

      await _completeRegistration(authProvider);
    }
  }

  Future<void> _completeRegistration(AuthProvider authProvider) async {
    final success = await authProvider.signup(
      name: _name,
      mobile: _phone,
      dob: _dob,
      gender: _gender,
      collegeId: authProvider.colleges
          .firstWhere((c) => c.name == _college!)
          .id,
      hostelId: authProvider.canteens.firstWhere((h) => h.name == _canteen!).id,
    );

    if (!success) {
      _showSnackBar(authProvider.errorMessage ?? 'Registration failed.');
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AppEntryPoint()),
      (route) => false,
    );
    // AuthWrapper will handle navigation to HomePage on success
  }

  // --- UI Building Methods for Each Step ---

  Widget _buildEmailInputStep(AuthProvider authProvider) {
    return _buildPageWrapper(
      title: 'Welcome to\ncanteenApp',
      formKey: _emailFormKey,
      children: [
        Text(
          'Get In',
          style: const TextStyle(
            fontSize: 28,
            fontVariations: <FontVariation>[FontVariation('wght', 800)],
            fontFamily: 'Satoshi',
            color: AppColors.bodyText,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 30),
        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: _inputDecoration.copyWith(hintText: "Enter Email"),
          style: _inputTextStyle,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your email';
            }
            if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
              return 'Please enter a valid email';
            }
            return null;
          },
        ),
        const SizedBox(height: 15),
        authProvider.isLoading
            ? DotDotDotLoading()
            : _getButton("Continue", () => _handleEmailSubmit(authProvider)),
      ],
    );
  }

  Widget _buildOtpVerificationStep(AuthProvider authProvider) {
    return _buildPageWrapper(
      title: 'Verify Your Account',
      formKey: _otpFormKey,
      enableBack: true,
      onBack: () {
        _otpController.clear();
        setState(() {
          _otpInitialSendAttempted =
              false; // Allow re-sending if user goes back
        });
        _pageController.jumpToPage(0); // Go back to the email input page
      },
      children: [
        Text(
          'Get verified',
          style: const TextStyle(
            fontSize: 28,
            fontVariations: <FontVariation>[FontVariation('wght', 800)],
            fontFamily: 'Satoshi',
            color: AppColors.bodyText,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 30),
        Text(
          'Please enter the OTP sent to ${authProvider.userEmail ?? _email}',
          style: const TextStyle(
            fontSize: 14,
            fontVariations: <FontVariation>[FontVariation('wght', 500)],
            fontFamily: 'Satoshi',
            color: AppColors.hintText,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),

        TextFormField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          style: _inputTextStyle,
          decoration: _inputDecoration.copyWith(
            hintText: 'Enter OTP',
            prefixIcon: const Icon(
              Icons.sms_outlined,
              color: AppColors.icon,
              size: 20,
            ),
            counterText: "", // Hide character counter
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter the OTP';
            }
            if (value.length != 6) {
              return 'OTP must be 6 digits';
            }
            return null;
          },
        ),
        const SizedBox(height: 2),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: authProvider.isLoading
                ? null
                : () async {
                    // Resend OTP using the stored email in AuthProvider or local _email
                    await _sendOtpForAuthFlow();
                  },
            child: Text(
              'Resend OTP',
              style: _inputTextStyle.copyWith(fontSize: 13),
            ),
          ),
        ),
        const SizedBox(height: 10),
        authProvider.isLoading
            ? DotDotDotLoading()
            : _getButton(
                "Verify & Continue",
                () => _handleOtpSubmit(authProvider),
              ),
      ],
    );
  }

  Widget _buildDetailsInputStep(AuthProvider authProvider) {
    return _buildPageWrapper(
      title: 'Enter Details',
      formKey: _detailsFormKey,
      enableBack: true,
      onBack: () =>
          _pageController.jumpToPage(0), // Always go back to OTP from here
      children: [
        Text(
          'Register Yourself',
          style: const TextStyle(
            fontSize: 28,
            fontVariations: <FontVariation>[FontVariation('wght', 800)],
            fontFamily: 'Satoshi',
            color: AppColors.bodyText,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 30),
        TextFormField(
          controller: _nameController,
          style: _inputTextStyle,
          decoration: _inputDecoration.copyWith(
            labelText: "Name",
            labelStyle: _inputTextStyle,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your name';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        TextFormField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          style: _inputTextStyle,
          decoration: _inputDecoration.copyWith(
            labelText: "Phone No.",
            labelStyle: _inputTextStyle,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your phone number';
            }
            // Basic phone number validation (e.g., 10 digits for India)
            if (!RegExp(r'^\d{10}$').hasMatch(value)) {
              return 'Please enter a valid 10-digit phone number';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: () async {
            final DateTime? picked = await showDatePicker(
              context: context,
              initialDate:
                  _dob ??
                  DateTime.now().subtract(const Duration(days: 365 * 18)),
              firstDate: DateTime(1900),
              lastDate: DateTime.now(),
            );
            if (picked != null && picked != _dob) {
              setState(() {
                _dob = picked;
                _dobController.text = DateFormat('dd/MM/yyyy').format(picked);
              });
            }
          },
          child: AbsorbPointer(
            child: TextFormField(
              controller: _dobController,
              style: _inputTextStyle,
              decoration: _inputDecoration.copyWith(
                labelText: 'Date of Birth (Optional)',
                labelStyle: _inputTextStyle,
                hintText: 'Select Date',
                suffixIcon: const Icon(
                  Icons.calendar_month,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              validator: (value) {
                // if (_dob == null) {
                //   return 'Please select your Date of Birth';
                // }
                return null;
              },
            ),
          ),
        ),
        const SizedBox(height: 20),
        DropdownButtonFormField<String>(
          onChanged: (String? newValue) {
            setState(() {
              _gender = newValue;
            });
          },
          dropdownColor: Colors.black,
          value: _gender,
          style: _inputTextStyle,
          decoration: _inputDecoration.copyWith(
            // hintText: "Select Gender",
            labelText: "Gender (Optional)",
            labelStyle: _inputTextStyle,
          ),
          items: _genders.map((String gender) {
            return DropdownMenuItem<String>(value: gender, child: Text(gender));
          }).toList(),
          validator: (value) {
            // if (value == null) {
            //   return 'Please select your Gender';
            // }
            return null;
          },
        ),
        const SizedBox(height: 12),
        AgreementTick(controller: controller),

        const SizedBox(height: 30),
        authProvider.isLoading
            ? DotDotDotLoading()
            : ValueListenableBuilder<bool>(
                valueListenable: controller,
                builder: (_, agreed, __) => _getButton(
                  "Continue",
                  () => _handleDetailsSubmit(authProvider),
                  disabled: !agreed,
                ),
              ),
      ],
    );
  }

  Widget _buildSelectionStep(AuthProvider authProvider) {
    return _buildPageWrapper(
      title: 'Select Your\nCollege & Hostel',
      formKey: _selectionFormKey,
      enableBack: true,
      onBack: _previousPage,
      children: [
        Text(
          'Tell us',
          style: const TextStyle(
            fontSize: 28,
            fontVariations: <FontVariation>[FontVariation('wght', 800)],
            fontFamily: 'Satoshi',
            color: AppColors.bodyText,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 30),
        Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            return Column(
              children: [
                DropdownButtonFormField<String>(
                  onChanged: (String? newValue) {
                    authProvider.fetchCanteens(
                      collegeId: authProvider.colleges
                          .firstWhere((college) => college.name == newValue)
                          .id,
                    );
                    setState(() {
                      _college = newValue;
                    });
                  },
                  dropdownColor: Colors.black,
                  value: _college,
                  style: _inputTextStyle,
                  decoration: _inputDecoration.copyWith(
                    // hintText: 'Search Your College',
                    labelText: 'Search Your College',
                    labelStyle: _inputTextStyle,
                    prefixIcon: const Icon(
                      Icons.school_outlined,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  items: authProvider.colleges.map((UserCollege college) {
                    return DropdownMenuItem<String>(
                      value: college.name,
                      child: Text(college.shortcode!),
                    );
                  }).toList(),

                  validator: (value) {
                    if (value == null) {
                      return 'Please select your College';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  onChanged: (String? newValue) {
                    setState(() {
                      _canteen = newValue;
                    });
                  },
                  dropdownColor: Colors.black,
                  value: _canteen,
                  style: _inputTextStyle,
                  decoration: _inputDecoration.copyWith(
                    // hintText: 'Search Your Hostel',
                    labelText: 'Search Your Hostel',
                    labelStyle: _inputTextStyle,
                    prefixIcon: const Icon(
                      Icons.house_outlined,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  items: authProvider.canteens.map((Hostel canteen) {
                    return DropdownMenuItem<String>(
                      value: canteen.name,
                      child: Text(canteen.name),
                    );
                  }).toList(),
                  validator: (value) {
                    if (value == null) {
                      return 'Please select your Hostel';
                    }
                    return null;
                  },
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        authProvider.isLoading
            ? DotDotDotLoading()
            : _getButton(
                "Continue",
                () => _handleSelectionSubmit(authProvider),
              ),
      ],
    );
  }

  // --- Generic Page Wrapper for consistent UI ---
  Widget _buildPageWrapper({
    required String title,
    required GlobalKey<FormState> formKey,
    required List<Widget> children,
    bool enableBack = false,
    VoidCallback? onBack,
  }) {
    return SafeArea(
      child: Stack(
        children: [
          if (enableBack)
            Positioned(
              top: 30,
              left: 20,
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: AppColors.icon,
                ),
                onPressed: onBack,
              ),
            ),
          Center(
            child: SingleChildScrollView(
              // Added SingleChildScrollView
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 30),
                    ...children,
                    // Consumer<AuthProvider>(
                    //   builder: (context, authProvider, child) {
                    //     if (authProvider.errorMessage != null) {
                    //       return Padding(
                    //         padding: const EdgeInsets.only(top: 16.0),
                    //         child: Text(
                    //           authProvider.errorMessage!,
                    //           style: const TextStyle(
                    //             fontSize: 14,
                    //             fontVariations: <FontVariation>[
                    //               FontVariation('wght', 500),
                    //             ],
                    //             fontFamily: 'Satoshi',
                    //             color: Colors.red,
                    //           ),
                    //           textAlign: TextAlign.center,
                    //         ),
                    //       );
                    //     }
                    //     return const SizedBox.shrink();
                    //   },
                    // ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          return PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(), // Disable swipe
            children: [
              _buildEmailInputStep(authProvider),
              _buildOtpVerificationStep(authProvider),
              _buildDetailsInputStep(authProvider),
              _buildSelectionStep(authProvider),
            ],
          );
        },
      ),
    );
  }
}
