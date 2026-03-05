import 'package:canteenapp/utils/colors_app.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:canteenapp/providers/auth_provider.dart';
import 'package:canteenapp/providers/food_provider.dart';

import 'package:canteenapp/widgets/cards/card.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FoodProvider>(context, listen: false).fetchOrders(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final foodProvider = Provider.of<FoodProvider>(context, listen: false);
    MediaQueryData mediaQueryData = MediaQuery.of(context);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await foodProvider.fetchOrders(context);
            // await foodProvider.fetchSlots(context, authProvider.user?.hostel?.name);
          },
          child: CustomScrollView(
            slivers: <Widget>[
              SliverToBoxAdapter(child: const SizedBox(height: 30)),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 30),
                sliver: SliverAppBar(
                  floating: true,
                  // pinned: true,
                  backgroundColor: const Color.fromARGB(0, 255, 255, 255),
                  scrolledUnderElevation: 0,
                  flexibleSpace: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,

                    children: [
                      Text(
                        "Orders",
                        // textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 20,
                          fontVariations: const <FontVariation>[
                            FontVariation('wght', 500),
                          ],
                          color: AppColors.topBarTitle,
                          fontFamily: 'Satoshi',
                        ),
                      ),
                      Consumer<AuthProvider>(
                        builder: (context, authProvider, child) {
                          return Text(
                            "${authProvider.user?.username}",
                            // textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 17,
                              fontVariations: const <FontVariation>[
                                FontVariation('wght', 400),
                              ],
                              color: AppColors.topBarTitle,
                              fontFamily: 'Satoshi',
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 25),
                sliver: Consumer<FoodProvider>(
                  builder: (context, canteenProvider, _) {
                    final _orders = canteenProvider.orders.toList();
                    final _orderHistory = canteenProvider.orderHistory.toList();
                    if (_orders.isEmpty && _orderHistory.isEmpty) {
                      return SliverToBoxAdapter(
                        child: SizedBox(
                          height: mediaQueryData.size.height * 0.7,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/icons/icons8-receipt-100.png',
                                  width: 90,
                                ),
                                SizedBox(height: 10,),
                                Text(
                                  "no orders yet",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontVariations: const <FontVariation>[
                                      FontVariation('wght', 400),
                                    ],
                                    fontFamily: 'Satoshi',
                                    color: AppColors.cardText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    return SliverList(
                      delegate: SliverChildListDelegate([
                        if (_orders.isNotEmpty) ...[
                          ..._orders
                              .map((o) => OrderCard(orderInstance: o))
                              .toList(),
                        ],
                        if (_orderHistory.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          const Text(
                            "Past Orders",
                            style: TextStyle(
                              fontSize: 20,
                              fontVariations: const <FontVariation>[
                                FontVariation('wght', 500),
                              ],
                              color: AppColors.topBarTitle,
                              fontFamily: 'Satoshi',
                            ),
                          ),
                          const SizedBox(height: 20),
                          ..._orderHistory
                              .map((o) => OrderCard(orderInstance: o))
                              .toList(),
                        ],
                      ]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
