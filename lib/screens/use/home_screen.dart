import 'package:canteenapp/data_models/food_model.dart';
import 'package:canteenapp/providers/cart_provider.dart';
import 'package:canteenapp/providers/food_provider.dart';
import 'package:canteenapp/providers/auth_provider.dart';
import 'package:canteenapp/utils/api_urls.dart';
import 'package:canteenapp/utils/colors_app.dart';
import 'package:provider/provider.dart';
import 'package:canteenapp/global/local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:canteenapp/widgets/cards/card.dart';
import 'package:canteenapp/widgets/buttons/button.dart';

import 'menu_screen.dart';
import 'profile_screen.dart';

import 'order_screen.dart';
import 'cart_screen.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:canteenapp/main.dart';

import 'dart:math';

List<Food> pickAtMostTwo<T>(List<Food> items) {
  if (items.isEmpty) return [];

  final random = Random();

  if (items.length == 1) {
    return [items.first];
  }

  // items.length >= 2
  final firstIndex = random.nextInt(items.length);
  int secondIndex;
  do {
    secondIndex = random.nextInt(items.length);
  } while (secondIndex == firstIndex);

  return [items[firstIndex], items[secondIndex]];
}

class NavigationController with ChangeNotifier {
  static NavigationController? _instance;

  int _selectedIndex = 1;
  final List<Widget> pages = [OrdersPage(), HomePage(), const CartPage()];

  int get selectedIndex => _selectedIndex;

  double highlightPos = 0.5; // center by default

  void setIndex(int index) {
    if (_selectedIndex == index) return;

    _selectedIndex = index;

    // Move gradient peak to match tab positions
    if (index == 0) {
      highlightPos = 0.05;
    } else if (index == 1) {
      highlightPos = 0.5;
    } else {
      highlightPos = 0.95;
    }

    notifyListeners();
  }

  static NavigationController get instance {
    _instance ??= NavigationController();
    return _instance!;
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final NavigationController _controller = NavigationController.instance;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _controller.selectedIndex);

    _controller.addListener(() {
      final newIndex = _controller.selectedIndex;
      final currentIndex = _pageController.page?.round() ?? newIndex;
      final diff = (newIndex - currentIndex).abs();

      if (diff > 1) {
        // Jump instantly for big leaps
        _pageController.jumpToPage(newIndex);
      } else {
        // Animate for small moves
        _pageController.animateToPage(
          newIndex,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    });

    _setupFCM(); // initialize once, app-wide
    _initializer();
  }

  void _setupFCM() async {
    final fcm = FirebaseMessaging.instance;

    // Request notification permission (iOS + Android 13+)
    NotificationSettings settings = await fcm.requestPermission();
    print("Permission: ${settings.authorizationStatus}");

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Get FCM token (send this to your backend if needed)
    String? token = await fcm.getToken();
    authProvider.saveFCM(token);

    // Foreground message → show local notification
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("Foreground msg: ${message.notification?.title}");
      _showLocal(message);
    });

    // App opened from notification (terminated → opened)
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        print("Initial message: ${message.notification?.title}");
      }
    });

    // App in background → user taps notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("Opened from background: ${message.notification?.title}");
    });

    FirebaseMessaging.instance.subscribeToTopic("all");
  }

  void _showLocal(RemoteMessage msg) {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'channel_id', // must match manifest meta-data
          'channel_name',
          importance: Importance.high,
          priority: Priority.high,
        );
    const NotificationDetails notiDetails = NotificationDetails(
      android: androidDetails,
    );

    localNoti.show(
      0,
      msg.notification?.title ?? "No title",
      msg.notification?.body ?? "No body",
      notiDetails,
    );
  }

  void _initializer() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final foodProvider = Provider.of<FoodProvider>(context, listen: false);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    await authProvider.fetchUser();

    await authProvider.fetchColleges();
    if (authProvider.user != null && authProvider.user!.college != null) {
      await authProvider.fetchCanteens(
        collegeId: authProvider.user!.college!.id,
      );
    }

    await authProvider.fetchAd();
    if (authProvider.fcmToken != '' && authProvider.fcmToken!.isNotEmpty) {
      await authProvider.updateFCMToken();
    }
    await foodProvider.fetchFoodData();
    // await foodProvider.fetchSlots(context, authProvider.user?.hostel?.name);
    await cartProvider.fetchUserCart(context);
    await foodProvider.fetchOrders(context);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // STATIC BACKGROUND
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.7, -0.9),
                radius: 2,
                colors: [Color(0xFF1A1A1A), Color(0xFF0A0A0A)],
              ),
            ),
          ),
          PageView(
            controller: _pageController,
            children: _controller.pages,
            onPageChanged: (index) {
              _controller.setIndex(index);

              if (index == 0) {
                // order page at the index 0
                final foodProvider = Provider.of<FoodProvider>(
                  context,
                  listen: false,
                );
                foodProvider.fetchOrders(context);
              }

              if (index == 2) {
                // CartPage is at index 2
                final cartProvider = Provider.of<CartProvider>(
                  context,
                  listen: false,
                );
                cartProvider.fetchUserCart(context);
                print("Fetched Cart.");
              }
            },
          ),
        ],
      ),
      bottomNavigationBar: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(
                  width: 0, // no solid line, gradient will handle it
                  color: Colors.transparent,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Gradient top border
                Container(
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0xFF0A0A0A), // low
                        Color(0xFFC89B3C), // high
                        Color(0xFF0A0A0A), // low
                      ],
                      stops: [0.0, _controller.highlightPos, 1.0],
                    ),
                  ),
                ),

                // Your NavigationBar
                NavigationBar(
                  selectedIndex: _controller.selectedIndex,
                  onDestinationSelected: _controller.setIndex,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
                  backgroundColor: AppColors.bottomBarBG,
                  indicatorColor: AppColors.bottomBarIndicator,
                  height: 60,
                  destinations: const [
                    NavigationDestination(
                      selectedIcon: Icon(
                        Icons.receipt_long,
                        color: AppColors.iconSelected,
                      ),
                      icon: Icon(
                        Icons.receipt_long_outlined,
                        color: AppColors.iconNotSelected,
                      ),
                      label: 'Orders',
                    ),
                    NavigationDestination(
                      selectedIcon: Icon(
                        Icons.home,
                        color: AppColors.iconSelected,
                      ),
                      icon: Icon(
                        Icons.home_outlined,
                        color: AppColors.iconNotSelected,
                      ),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      selectedIcon: Icon(
                        Icons.shopping_cart,
                        color: AppColors.iconSelected,
                      ),
                      icon: Icon(
                        Icons.shopping_cart_outlined,
                        color: AppColors.iconNotSelected,
                      ),
                      label: 'Cart',
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // Fetch home data only once when the widget is inserted into the tree
    WidgetsBinding.instance.addPostFrameCallback((_) {});
  }

  @override
  Widget build(BuildContext context) {
    final foodProvider = Provider.of<FoodProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // The main scaffold that holds the entire page layout.
    return Scaffold(
      backgroundColor: AppColors.mainTheme,
      body: SafeArea(
        // SafeArea ensures the content is not obscured by system UI like the notch or status bar.
        child: RefreshIndicator(
          onRefresh: () async {
            await foodProvider.fetchFoodData();
            await authProvider.fetchAd();
            // await foodProvider.fetchSlots(context, authProvider.user?.hostel?.name);
          },
          child: CustomScrollView(
            slivers: <Widget>[
              SliverToBoxAdapter(child: const SizedBox(height: 10)),
              SliverPadding(
                padding: EdgeInsets.only(top: 20.0),
                sliver: SliverAppBar(
                  floating: true,
                  // pinned: true,
                  backgroundColor: const Color.fromARGB(0, 255, 255, 255),
                  scrolledUnderElevation: 0,
                  flexibleSpace: Container(
                    padding: const EdgeInsets.only(left: 25, right: 25),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => {
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  pageBuilder: (_, __, ___) =>
                                      MenuPage(isSearch: true),
                                  transitionsBuilder:
                                      (_, animation, __, child) {
                                        return FadeTransition(
                                          opacity: animation,
                                          child: child,
                                        );
                                      },
                                ),
                              ),
                            },
                            child: Container(
                              padding: EdgeInsets.only(
                                top: 15,
                                bottom: 15,
                                left: 35,
                              ),
                              margin: EdgeInsets.only(right: 25),
                              decoration: BoxDecoration(
                                color: AppColors.searchBar,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                'Search',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontVariations: const <FontVariation>[
                                    FontVariation('wght', 500),
                                  ],
                                  color: const Color(0xFFD6A84D),
                                  fontFamily: 'Satoshi',
                                ),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: SvgPicture.asset(
                            "assets/icons/profile.svg",
                            width: 25,
                            height: 25,
                            color: AppColors.cardText,
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              PageRouteBuilder(
                                pageBuilder: (_, __, ___) => ProfilePage(),
                                transitionsBuilder: (_, animation, __, child) {
                                  final curved = CurvedAnimation(
                                    parent: animation,
                                    curve: Curves.easeOutCubic,
                                  );

                                  final offsetAnimation = Tween<Offset>(
                                    begin: const Offset(1.2, 0.0),
                                    end: Offset.zero,
                                  ).animate(curved);

                                  final fadeAnimation = Tween<double>(
                                    begin: 0.0,
                                    end: 1.0,
                                  ).animate(curved);

                                  return FadeTransition(
                                    opacity: fadeAnimation,
                                    child: SlideTransition(
                                      position: offsetAnimation,
                                      child: child,
                                    ),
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
              ),
              SliverToBoxAdapter(
                child: Container(
                  margin: EdgeInsets.only(
                    top: 20,
                    left: 25,
                    right: 25,
                    bottom: 20,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Consumer<AuthProvider>(
                    builder: (context, authProvider, _) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(15.0),
                        child: Image.network(authProvider.ad_path),
                      );
                    },
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.only(left: 25, right: 25),
                sliver: Builder(
                  builder: (context) {
                    final items = foodProvider.foodItems;

                    if (items.isNotEmpty) {
                      final trendList = (items.length > 1)
                          ? [...pickAtMostTwo(items)]
                          : [items[0]];

                      return SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          return FoodCard(food: trendList[index]);
                        }, childCount: trendList.length),
                      );
                    } else {
                      return SliverToBoxAdapter(child: SizedBox(height: 10));
                    }
                  },
                ),
              ),
              SliverToBoxAdapter(child: const SizedBox(height: 20)),

              SliverToBoxAdapter(
                child: Container(
                  margin: EdgeInsetsGeometry.symmetric(horizontal: 25),
                  child: ButtonT1(
                    title: "Explore Menu",
                    onPressed: () {
                      Navigator.of(context).push(
                        PageRouteBuilder(
                          pageBuilder: (_, __, ___) => MenuPage(),
                          transitionsBuilder: (_, animation, __, child) {
                            final curved = CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutCubic,
                            );

                            final offsetAnimation = Tween<Offset>(
                              begin: const Offset(1.2, 0.0),
                              end: Offset.zero,
                            ).animate(curved);

                            final fadeAnimation = Tween<double>(
                              begin: 0.0,
                              end: 1.0,
                            ).animate(curved);

                            return FadeTransition(
                              opacity: fadeAnimation,
                              child: SlideTransition(
                                position: offsetAnimation,
                                child: child,
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
              SliverToBoxAdapter(child: const SizedBox(height: 20)),
              // SliverToBoxAdapter(
              //   child: Text(
              //     "Recent Orders",
              //     textAlign: TextAlign.center,
              //     style: TextStyle(
              //       fontSize: 24,
              //       fontVariations: const <FontVariation>[
              //         FontVariation('wght', 600),
              //       ],
              //       color: Colors.black,
              //       fontFamily: 'Satoshi',
              //     ),
              //   ),
              // ),
              // SliverToBoxAdapter(child: const SizedBox(height: 10)),

              // Consumer<FoodProvider>(
              //   builder: (context, foodProvider, _) {
              //     final foodList = foodProvider.foodItems;
              //     final List<Food> recentList = [];

              //     if (foodProvider.orders.isNotEmpty) {
              //       for (var orderItem in foodProvider.orders[0].orderList) {
              //         recentList.add(
              //           foodList.firstWhere((food) => food.id == orderItem.id),
              //         );
              //       }

              //       return SliverPadding(
              //         padding: EdgeInsets.symmetric(horizontal: 25),
              //         sliver: SliverList(
              //           delegate: SliverChildBuilderDelegate(
              //             (context, index) => FoodCard(food: recentList[index]),
              //             childCount: recentList.length,
              //           ),
              //         ),
              //       );
              //     }
              //     return SliverToBoxAdapter(child: const SizedBox(height: 10));
              //   },
              // ),
              SliverToBoxAdapter(child: const SizedBox(height: 10)),
            ],
          ),
        ),
      ),
    );
  }
}
