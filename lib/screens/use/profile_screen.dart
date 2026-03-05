import 'package:canteenapp/data_models/user_model.dart';
import 'package:canteenapp/main.dart';
import 'package:canteenapp/utils/colors_app.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:canteenapp/providers/food_provider.dart';
import 'package:canteenapp/providers/auth_provider.dart';

import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:webview_flutter/webview_flutter.dart';

class IFramePage extends StatelessWidget {
  final String url;
  final String title;
  const IFramePage({required this.title, required this.url, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: WebViewWidget(
        controller: WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..loadRequest(Uri.parse(url)),
      ),
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePage();
}

class _ProfilePage extends State<ProfilePage> {
  bool isEditing = false;

  String selectedValueCollege = '';
  List<String> collegeOptions = [];

  String selectedValueCanteen = '';
  List<String> hostelOptions = [];

  String selectedValueGender = 'Other';
  List<String> genderOptions = ['Male', 'Female', 'Other'];

  DateTime? _dob;

  final nameController = TextEditingController(text: '');
  final phoneController = TextEditingController(text: '');
  final emailController = TextEditingController(text: '');
  final _dobController = TextEditingController();

  final Map<String, double> dimensions = {
    "labelLeft": 18,
    "labelBottom": 5,
    "fontSize": 16,
    "wght": 700,
  };

  final Map<String, Color> colorSet = {
    "enabledState": Colors.white,
    "disabledState": Colors.grey,
    "dropDownColor": Colors.black,
  };

  InputDecoration curSets = InputDecoration(
    filled: true,
    fillColor: AppColors.surfaceTheme,
    isDense: true,

    disabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: AppColors.surfaceBorder, width: 2),
    ),

    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: AppColors.surfaceBorder, width: 2),
    ),

    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: Colors.blue, width: 2),
    ),

    contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
  );

  @override
  void initState() {
    super.initState();
    // Initialize controllers with current user data if available
    _initializeDetails();
  }

  void _initializeDetails() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // await authProvider.fetchCanteens();
    // await authProvider.fetchColleges();

    collegeOptions = authProvider.colleges
        .map((college) => college.name)
        .toList();
    hostelOptions = authProvider.canteens
        .map((canteen) => canteen.name)
        .toList();

    final user = authProvider.user;
    if (user != null) {
      nameController.text = user.name;
      phoneController.text = user.mobile;
      emailController.text = user.email;
      _dobController.text = (user.dob != null && user.dob!.isNotEmpty)
          ? user.dob!
          : "";

      _dob = DateFormat("yyyy-MM-dd").parse(
        (user.dob != null && user.dob!.isNotEmpty) ? user.dob! : "2004-01-01",
      );
      selectedValueCollege =
          user.college?.id.toString() ?? collegeOptions.first;
      selectedValueCanteen = user.hostel?.name ?? hostelOptions.first;
      selectedValueGender = user.gender ?? genderOptions.last;
    }
  }

  void _saveProfile() async {
    setState(() {
      isEditing = false;
    });
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;
    if (user != null) {
      await authProvider.updateUser(
        user.copyWith(
          name: nameController.text,
          mobile: phoneController.text,
          dob: _dobController.text,
          college: authProvider.colleges.firstWhere(
            (college) => (college.id).toString() == selectedValueCollege,
          ),
          hostel: authProvider.canteens.firstWhere(
            (canteen) => canteen.name == selectedValueCanteen,
          ),
          gender: selectedValueGender,
        ),
      );
    }

    _stopEdit();
  }

  void _stopEdit() {
    setState(() {
      isEditing = false;
    });
    _initializeDetails();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await authProvider.fetchUser();
            _initializeDetails();
          },
          child: CustomScrollView(
            slivers: <Widget>[
              SliverToBoxAdapter(child: const SizedBox(height: 32)),
              SliverAppBar(
                backgroundColor: const Color.fromARGB(0, 255, 255, 255),
                surfaceTintColor: const Color.fromARGB(0, 255, 255, 255),
                floating: true,
                // pinned: true,
                leading: IconButton(
                  icon: Image.asset(
                    'assets/icons/iconmonstr-arrow-left-lined-96.png',
                    width: 25,
                  ),
                  iconSize: 20,
                  onPressed: () {
                    Navigator.of(context).pop();
                    _stopEdit();
                  },
                ),
                flexibleSpace: Container(
                  margin: EdgeInsets.only(left: 55, right: 15, top: 12),
                  child: Text(
                    'User Profile',
                    style: TextStyle(
                      fontSize: 22,
                      fontVariations: const <FontVariation>[
                        FontVariation('wght', 800),
                      ],
                      color: AppColors.cardTextprime,
                      fontFamily: 'Satoshi',
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: const SizedBox(height: 15)),
              SliverToBoxAdapter(
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 30),
                  child: Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Consumer<AuthProvider>(
                          //   builder: (context, authProvider, child) {
                          //     return IconButton(
                          //       onPressed: () {
                          //         authProvider.logout();
                          //         Navigator.of(context).pop();
                          //       },
                          //       icon: Icon(
                          //         Icons.logout_rounded,
                          //         color: AppColors.icon,
                          //       ),
                          //     );
                          //   },
                          // ),
                          // Email
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: EdgeInsets.only(
                                  left: dimensions["labelLeft"] ?? 0,
                                  bottom: dimensions["labelBottom"] ?? 0,
                                ),
                                child: Text(
                                  "Email",
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontSize: dimensions["fontSize"] ?? 0,
                                    fontVariations: <FontVariation>[
                                      FontVariation(
                                        'wght',
                                        (dimensions["wght"] ?? 500),
                                      ),
                                    ],
                                    color: AppColors.bodyText,
                                    fontFamily: 'Satoshi',
                                  ),
                                ),
                              ),

                              // SliverToBoxAdapter(child: const SizedBox(height: 5)),
                              TextField(
                                controller: emailController,
                                enabled: false,
                                cursorHeight: dimensions["fontSize"] ?? 0,

                                style: TextStyle(
                                  fontSize: dimensions["fontSize"] ?? 0,
                                  fontVariations: <FontVariation>[
                                    FontVariation(
                                      'wght',
                                      (dimensions["wght"] ?? 500),
                                    ),
                                  ],
                                  color: colorSet["disabledState"],
                                  fontFamily: 'Satoshi',
                                ),
                                decoration: curSets,
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),
                          // Name
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: EdgeInsets.only(
                                  left: dimensions["labelLeft"] ?? 0,
                                  bottom: dimensions["labelBottom"] ?? 0,
                                ),
                                child: Text(
                                  "Name",
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontSize: dimensions["fontSize"] ?? 0,
                                    fontVariations: <FontVariation>[
                                      FontVariation(
                                        'wght',
                                        (dimensions["wght"] ?? 500),
                                      ),
                                    ],
                                    color: AppColors.bodyText,
                                    fontFamily: 'Satoshi',
                                  ),
                                ),
                              ),

                              // SliverToBoxAdapter(child: const SizedBox(height: 5)),
                              TextField(
                                controller: nameController,
                                enabled: isEditing,
                                cursorHeight: dimensions["fontSize"] ?? 0,
                                style: TextStyle(
                                  fontSize: dimensions["fontSize"] ?? 0,
                                  fontVariations: <FontVariation>[
                                    FontVariation(
                                      'wght',
                                      (dimensions["wght"] ?? 500),
                                    ),
                                  ],
                                  color: isEditing
                                      ? colorSet["enabledState"]
                                      : colorSet["disabledState"],
                                  fontFamily: 'Satoshi',
                                ),
                                decoration: curSets,
                              ),
                            ],
                          ),

                          // Phone Number
                          const SizedBox(height: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: EdgeInsets.only(
                                  left: dimensions["labelLeft"] ?? 0,
                                  bottom: dimensions["labelBottom"] ?? 0,
                                ),
                                child: Text(
                                  "Phone No.",
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontSize: dimensions["fontSize"] ?? 0,
                                    fontVariations: <FontVariation>[
                                      FontVariation(
                                        'wght',
                                        (dimensions["wght"] ?? 500),
                                      ),
                                    ],
                                    color: AppColors.bodyText,
                                    fontFamily: 'Satoshi',
                                  ),
                                ),
                              ),

                              // SliverToBoxAdapter(child: const SizedBox(height: 5)),
                              TextField(
                                controller: phoneController,
                                enabled: isEditing,
                                cursorHeight: dimensions["fontSize"] ?? 0,
                                style: TextStyle(
                                  fontSize: dimensions["fontSize"] ?? 0,
                                  fontVariations: <FontVariation>[
                                    FontVariation(
                                      'wght',
                                      (dimensions["wght"] ?? 500),
                                    ),
                                  ],
                                  color: isEditing
                                      ? colorSet["enabledState"]
                                      : colorSet["disabledState"],
                                  fontFamily: 'Satoshi',
                                ),
                                decoration: curSets,
                              ),
                            ],
                          ),

                          // DOB
                          const SizedBox(height: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: EdgeInsets.only(
                                  left: dimensions["labelLeft"] ?? 0,
                                  bottom: dimensions["labelBottom"] ?? 0,
                                ),
                                child: Text(
                                  "Date of Birth (Optional)",
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontSize: dimensions["fontSize"] ?? 0,
                                    fontVariations: <FontVariation>[
                                      FontVariation(
                                        'wght',
                                        (dimensions["wght"] ?? 500),
                                      ),
                                    ],
                                    color: AppColors.bodyText,
                                    fontFamily: 'Satoshi',
                                  ),
                                ),
                              ),

                              // SliverToBoxAdapter(child: const SizedBox(height: 5)),
                              GestureDetector(
                                onTap: () async {
                                  if (isEditing) {
                                    final DateTime? picked =
                                        await showDatePicker(
                                          context: context,
                                          initialDate: _dob,
                                          firstDate: DateTime(1900),
                                          lastDate: DateTime.now(),
                                        );
                                    if (picked != null && picked != _dob) {
                                      setState(() {
                                        _dob = picked;
                                        _dobController.text = DateFormat(
                                          'yyyy-MM-dd',
                                        ).format(picked);
                                      });
                                    }
                                  }
                                },
                                child: AbsorbPointer(
                                  child: TextFormField(
                                    enabled: isEditing,
                                    controller: _dobController,
                                    style: TextStyle(
                                      fontSize: dimensions["fontSize"] ?? 0,
                                      fontVariations: <FontVariation>[
                                        FontVariation(
                                          'wght',
                                          (dimensions["wght"] ?? 500),
                                        ),
                                      ],
                                      color: isEditing
                                          ? colorSet["enabledState"]
                                          : colorSet["disabledState"],
                                      fontFamily: 'Satoshi',
                                    ),
                                    decoration: curSets.copyWith(
                                      labelText: 'Date of Birth (Optional)',
                                      labelStyle: TextStyle(
                                        fontSize: dimensions["fontSize"] ?? 0,
                                        fontVariations: <FontVariation>[
                                          FontVariation(
                                            'wght',
                                            (dimensions["wght"] ?? 500),
                                          ),
                                        ],
                                        color: isEditing
                                            ? colorSet["enabledState"]
                                            : colorSet["disabledState"],
                                        fontFamily: 'Satoshi',
                                      ),
                                      hintText: 'Select Date',
                                      suffixIcon: Icon(
                                        Icons.calendar_month,
                                        color: colorSet["enabledState"],
                                        size: 20,
                                      ),
                                    ),
                                    validator: (value) {
                                      if (_dob == null) {
                                        return 'Please select your Date of Birth';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // College and Hostel Dropdowns
                          Consumer<AuthProvider>(
                            builder: (context, authProvider, child) {
                              return Column(
                                children: [
                                  // College
                                  const SizedBox(height: 12),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        margin: EdgeInsets.only(
                                          left: dimensions["labelLeft"] ?? 0,
                                          bottom:
                                              dimensions["labelBottom"] ?? 0,
                                        ),
                                        child: Text(
                                          "College/University",
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                            fontSize:
                                                dimensions["fontSize"] ?? 0,
                                            fontVariations: <FontVariation>[
                                              FontVariation(
                                                'wght',
                                                (dimensions["wght"] ?? 500),
                                              ),
                                            ],
                                            color: AppColors.bodyText,
                                            fontFamily: 'Satoshi',
                                          ),
                                        ),
                                      ),
                                      IgnorePointer(
                                        ignoring:
                                            !isEditing, // disables interaction
                                        child: DropdownButtonFormField<String>(
                                          value: selectedValueCollege,
                                          onChanged: isEditing
                                              ? (value) async {
                                                  await authProvider
                                                      .fetchCanteens(
                                                        collegeId: int.parse(
                                                          value!,
                                                        ),
                                                      );
                                                  setState(() {
                                                    selectedValueCollege =
                                                        value;
                                                  });
                                                }
                                              : (value) {},
                                          items: authProvider.colleges.map((
                                            UserCollege college,
                                          ) {
                                            return DropdownMenuItem<String>(
                                              value: (college.id).toString(),
                                              child: Text(college.shortcode!),
                                            );
                                          }).toList(),
                                          style: TextStyle(
                                            fontSize: dimensions["fontSize"],
                                            fontFamily: 'Satoshi',
                                            fontVariations: [
                                              FontVariation(
                                                'wght',
                                                dimensions["wght"] ?? 500,
                                              ),
                                            ],
                                            color: isEditing
                                                ? colorSet["enabledState"]
                                                : colorSet["disabledState"],
                                          ),
                                          decoration: curSets,
                                          dropdownColor:
                                              colorSet["dropDownColor"],
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Hostel
                                  const SizedBox(height: 12),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        margin: EdgeInsets.only(
                                          left: dimensions["labelLeft"] ?? 0,
                                          bottom:
                                              dimensions["labelBottom"] ?? 0,
                                        ),
                                        child: Text(
                                          "Hostel",
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                            fontSize:
                                                dimensions["fontSize"] ?? 0,
                                            fontVariations: <FontVariation>[
                                              FontVariation(
                                                'wght',
                                                (dimensions["wght"] ?? 500),
                                              ),
                                            ],
                                            color: AppColors.bodyText,
                                            fontFamily: 'Satoshi',
                                          ),
                                        ),
                                      ),
                                      IgnorePointer(
                                        ignoring:
                                            !isEditing, // disables interaction
                                        child: DropdownButtonFormField<String>(
                                          dropdownColor:
                                              colorSet["dropDownColor"],
                                          value: selectedValueCanteen,
                                          onChanged: isEditing
                                              ? (value) {
                                                  setState(() {
                                                    selectedValueCanteen =
                                                        value!;
                                                  });
                                                }
                                              : (value) {},
                                          items: authProvider.canteens.map((
                                            Hostel hostel,
                                          ) {
                                            return DropdownMenuItem<String>(
                                              value: hostel.name,
                                              child: Text(hostel.name),
                                            );
                                          }).toList(),
                                          decoration: curSets,
                                          style: TextStyle(
                                            fontSize: dimensions["fontSize"],
                                            fontFamily: 'Satoshi',
                                            fontVariations: [
                                              FontVariation(
                                                'wght',
                                                dimensions["wght"] ?? 500,
                                              ),
                                            ],
                                            color: isEditing
                                                ? colorSet["enabledState"]
                                                : colorSet["disabledState"],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            },
                          ),

                          // Gender
                          const SizedBox(height: 20),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                margin: EdgeInsets.only(
                                  bottom: 4,
                                  right:
                                      12, // Add some spacing between label and dropdown
                                ),
                                child: Text(
                                  "Gender (Optional)",
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontSize: dimensions["fontSize"] ?? 0,
                                    fontVariations: <FontVariation>[
                                      FontVariation(
                                        'wght',
                                        (dimensions["wght"] ?? 500),
                                      ),
                                    ],
                                    color: AppColors.bodyText,
                                    fontFamily: 'Satoshi',
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 120,
                                child: IgnorePointer(
                                  ignoring: !isEditing, // disables interaction
                                  child: DropdownButtonFormField<String>(
                                    dropdownColor: colorSet["dropDownColor"],
                                    value: selectedValueGender,
                                    onChanged: isEditing
                                        ? (value) {
                                            setState(() {
                                              selectedValueGender =
                                                  value!; // ← fix here too
                                            });
                                          }
                                        : (value) {},
                                    items: genderOptions.map((String option) {
                                      return DropdownMenuItem<String>(
                                        value: option,
                                        child: Text(option),
                                      );
                                    }).toList(),
                                    decoration: curSets.copyWith(
                                      labelText: "Gender (Optional)",
                                      labelStyle: TextStyle(
                                        fontSize: dimensions["fontSize"] ?? 0,
                                        fontVariations: <FontVariation>[
                                          FontVariation(
                                            'wght',
                                            (dimensions["wght"] ?? 500),
                                          ),
                                        ],
                                        color: isEditing
                                            ? colorSet["enabledState"]
                                            : colorSet["disabledState"],
                                        fontFamily: 'Satoshi',
                                      ),
                                    ),
                                    style: TextStyle(
                                      fontSize: dimensions["fontSize"],
                                      fontFamily: 'Satoshi',
                                      fontVariations: [
                                        FontVariation(
                                          'wght',
                                          dimensions["wght"] ?? 500,
                                        ),
                                      ],
                                      color: isEditing
                                          ? colorSet["enabledState"]
                                          : colorSet["disabledState"],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 40),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Edit Button
                              Material(
                                color: isEditing
                                    ? AppColors.surfaceDimTheme
                                    : AppColors
                                          .surfaceTheme, // or any color you want
                                borderRadius: BorderRadius.circular(16),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () {
                                    setState(() {
                                      isEditing = true;
                                    });
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 26,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isEditing
                                          ? AppColors.surfaceDimTheme
                                          : AppColors.surfaceTheme,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: AppColors.surfaceBorder,
                                        width: 0.5,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.edit,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                        SizedBox(width: 10),
                                        Text(
                                          "Edit",
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontVariations: <FontVariation>[
                                              FontVariation('wght', 600),
                                            ],
                                            color: const Color(0xFFFFFFFF),
                                            fontFamily: 'Satoshi',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 10),
                              Material(
                                color: isEditing
                                    ? AppColors.surfaceTheme
                                    : AppColors.surfaceDimTheme,
                                // or any color you want
                                borderRadius: BorderRadius.circular(60),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(60),
                                  onTap: () {
                                    _saveProfile();
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 32,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isEditing
                                          ? AppColors.surfaceTheme
                                          : AppColors.surfaceDimTheme,

                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: AppColors.surfaceBorder,
                                        width: 0.5,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          "Save",
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontVariations: <FontVariation>[
                                              FontVariation('wght', 600),
                                            ],
                                            color: Color(0xFFFFFFFF),
                                            fontFamily: 'Satoshi',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 50),

                          RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 14,
                                fontVariations: <FontVariation>[
                                  FontVariation('wght', 500),
                                ],
                                fontFamily: 'Satoshi',
                                color: AppColors.bodyText,
                              ),
                              children: [
                                const TextSpan(text: 'Visit '),
                                TextSpan(
                                  text: 'Terms',
                                  style: const TextStyle(color: Colors.blue),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      Navigator.push(
                                        context,
                                        PageRouteBuilder(
                                          transitionDuration: Duration(
                                            milliseconds: 300,
                                          ),
                                          pageBuilder: (_, __, ___) => IFramePage(
                                            url: "https://www.neumind.in/terms",
                                            title: "Terms",
                                          ),
                                          transitionsBuilder:
                                              (_, animation, __, child) {
                                                final offsetAnimation =
                                                    Tween<Offset>(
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
                                const TextSpan(text: ', '),
                                TextSpan(
                                  text: 'Privacy Policy',
                                  style: const TextStyle(color: Colors.blue),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      Navigator.push(
                                        context,
                                        PageRouteBuilder(
                                          transitionDuration: Duration(
                                            milliseconds: 300,
                                          ),
                                          pageBuilder: (_, __, ___) => IFramePage(
                                            url:
                                                "https://www.neumind.in/privacy",
                                            title: "Privacy Policy",
                                          ),
                                          transitionsBuilder:
                                              (_, animation, __, child) {
                                                final offsetAnimation =
                                                    Tween<Offset>(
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
                                const TextSpan(text: ' or '),
                                TextSpan(
                                  text: 'Refund Policy',
                                  style: const TextStyle(color: Colors.blue),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      Navigator.push(
                                        context,
                                        PageRouteBuilder(
                                          transitionDuration: Duration(
                                            milliseconds: 300,
                                          ),
                                          pageBuilder: (_, __, ___) => IFramePage(
                                            url:
                                                "https://www.neumind.in/refund",
                                            title: "Refund Policy",
                                          ),
                                          transitionsBuilder:
                                              (_, animation, __, child) {
                                                final offsetAnimation =
                                                    Tween<Offset>(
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
                                const TextSpan(
                                  text:
                                      ' page in case of any related queries. \n\nOtherwise you can connect with us at: \n',
                                ),
                                const TextSpan(text: 'Email: '),
                                TextSpan(
                                  text: 'Contact@neumind.in\n',
                                  style: const TextStyle(color: Colors.blue),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      launchUrl(
                                        Uri.parse(
                                          "https://www.neumind.in/terms",
                                        ),
                                      );
                                    },
                                ),
                              ],
                            ),
                          ),

                          Column(
                            children: [
                              RichText(
                                text: TextSpan(
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontVariations: <FontVariation>[
                                      FontVariation('wght', 500),
                                    ],
                                    fontFamily: 'Satoshi',
                                    color: AppColors.bodyText,
                                  ),
                                  children: [],
                                ),
                              ),
                            ],
                          ),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Logout",
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontVariations: <FontVariation>[
                                    FontVariation('wght', 600),
                                  ],
                                  color: Color(0xFFFFFFFF),
                                  fontFamily: 'Satoshi',
                                ),
                              ),
                              Consumer<AuthProvider>(
                                builder: (context, authProvider, child) {
                                  return IconButton(
                                    onPressed: () {
                                      authProvider.logout();
                                      Navigator.of(context).pushAndRemoveUntil(
                                        MaterialPageRoute(
                                          builder: (_) => const AppEntryPoint(),
                                        ),
                                        (route) => false,
                                      );
                                    },
                                    icon: Icon(
                                      Icons.logout_rounded,
                                      color: AppColors.icon,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Material(
                                color: AppColors.surfaceTheme,
                                // borderRadius: BorderRadius.circular(12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    12,
                                  ), // optional radius
                                  side: BorderSide(
                                    color:
                                        AppColors.surfaceBorder, // border color
                                    width: 1, // border width
                                  ),
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder: (BuildContext context) {
                                        bool agreed = false;
                                        TextEditingController reasonController =
                                            TextEditingController();

                                        return StatefulBuilder(
                                          builder: (context, setState) {
                                            return AlertDialog(
                                              title: Text("Confirm Delete"),
                                              content: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    "We’re sorry to see you go. Deleting your account will permanently remove your profile and all associated data. This action cannot be undone.",
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontVariations:
                                                          <FontVariation>[
                                                            FontVariation(
                                                              'wght',
                                                              500,
                                                            ),
                                                          ],
                                                      color: Colors.black,
                                                      fontFamily: 'Satoshi',
                                                    ),
                                                  ),
                                                  SizedBox(height: 12),

                                                  TextField(
                                                    controller:
                                                        reasonController,
                                                    decoration: InputDecoration(
                                                      labelText:
                                                          "Help us improve by sharing why you’re leaving (optional).",
                                                      labelStyle: TextStyle(
                                                        fontSize: 12,
                                                        fontVariations:
                                                            <FontVariation>[
                                                              FontVariation(
                                                                'wght',
                                                                500,
                                                              ),
                                                            ],
                                                        color: Colors.black,
                                                        fontFamily: 'Satoshi',
                                                      ),
                                                      border:
                                                          OutlineInputBorder(),
                                                    ),
                                                    maxLines: 1,
                                                  ),
                                                  SizedBox(height: 12),
                                                  CheckboxListTile(
                                                    value: agreed,
                                                    onChanged: (value) {
                                                      setState(() {
                                                        agreed = value ?? false;
                                                      });
                                                    },
                                                    title: Text(
                                                      "I understand that my account and data will be permanently deleted.",
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        fontVariations:
                                                            <FontVariation>[
                                                              FontVariation(
                                                                'wght',
                                                                500,
                                                              ),
                                                            ],
                                                        color: Colors.black,
                                                        fontFamily: 'Satoshi',
                                                      ),
                                                    ),
                                                    controlAffinity:
                                                        ListTileControlAffinity
                                                            .leading,
                                                  ),
                                                  SizedBox(height: 12),
                                                  Text(
                                                    "Your account will be permanently deleted within 14 days. You will receive a confirmation email once the deletion is complete.",
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontVariations:
                                                          <FontVariation>[
                                                            FontVariation(
                                                              'wght',
                                                              500,
                                                            ),
                                                          ],
                                                      color: Colors.black,
                                                      fontFamily: 'Satoshi',
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.of(
                                                      context,
                                                    ).pop(); // cancel
                                                  },
                                                  child: Text("Cancel"),
                                                ),
                                                TextButton(
                                                  onPressed: agreed
                                                      ? () {
                                                          // handle delete
                                                          String reason =
                                                              reasonController
                                                                  .text
                                                                  .trim();
                                                          authProvider
                                                              .deleteAccount(
                                                                reason,
                                                              );
                                                          Navigator.of(
                                                            context,
                                                          ).pop();
                                                          Navigator.of(
                                                            context,
                                                          ).pushAndRemoveUntil(
                                                            MaterialPageRoute(
                                                              builder: (_) =>
                                                                  const AppEntryPoint(),
                                                            ),
                                                            (route) => false,
                                                          );
                                                          // use `reason` if needed
                                                        }
                                                      : null,
                                                  child: Text("Delete"),
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                      },
                                    );
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    child: Text(
                                      "Delete Account",
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontVariations: <FontVariation>[
                                          FontVariation('wght', 400),
                                        ],
                                        color: Colors.red[400],
                                        fontFamily: 'Satoshi',
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                        ],
                      );
                    },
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
