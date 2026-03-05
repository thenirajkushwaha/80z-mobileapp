import 'dart:ffi';

import 'package:canteenapp/data_models/cart_model.dart';
import 'package:canteenapp/data_models/slot_model.dart';
import 'package:canteenapp/providers/cart_provider.dart';
import 'package:canteenapp/providers/payment_provider.dart';
import 'package:canteenapp/screens/use/menu_screen.dart';
import 'package:canteenapp/services/payment_service.dart';
import 'package:canteenapp/utils/colors_app.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:canteenapp/providers/food_provider.dart';

import 'package:canteenapp/data_models/food_model.dart';

import 'package:canteenapp/widgets/cards/card.dart';

import 'dart:math';

List<T> pickRandomElements<T>(
  List<T> source,
  List<T> exclude, {
  int maxCount = 5,
}) {
  // filter out excluded items
  final filtered = source.where((e) => !exclude.contains(e)).toList();

  if (filtered.isEmpty) return [];

  // shuffle the list
  filtered.shuffle(Random());

  // take up to maxCount items
  return filtered.take(maxCount).toList();
}

// function to extract a particular field
List<T> extractField<T>(List<dynamic> objects, T Function(dynamic) selector) {
  return objects.map(selector).toList();
}

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPage();
}

class _CartPage extends State<CartPage> {
  String? selectedFilter = "DineIn";
  String _status = 'SDK not initialized';

  // with AutomaticKeepAliveClientMixin {
  //   @override
  //   void didChangeDependencies() {
  //     super.didChangeDependencies();
  //     // Called whenever widget becomes visible in PageView
  //     _onVisible();
  //   }

  //   void _onVisible() {
  //     Provider.of<CartProvider>(context, listen: false).fetchUserCart(context);
  //   }

  //   @override
  //   bool get wantKeepAlive => true;

  void initState() {
    super.initState();
    // Initializations if any
    // _initializePhonePe();
  }

  Future<void> _initializePhonePe() async {
    bool ok = await PaymentService.initSDK(
      environment: "PRODUCTION",
      merchantId: "M23ZYGA7QIB15",
      flowId:
          "flow_${DateTime.now().millisecondsSinceEpoch}", // ✅ interpolated properly
      enableLogging: true,
    );

    // setState(() {
    //   _status = ok ? 'SDK Initialized' : 'SDK Init Failed';
    // });
  }

  static Widget _buildRow(
    String label,
    String prefix,
    double value, {
    bool isBold = false,
    bool isFree = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontVariations: <FontVariation>[
                FontVariation('wght', isBold ? 800 : 400),
              ],
              color: AppColors.cardTextprime,
              fontFamily: 'Satoshi',
              fontSize: 16,
            ),
          ),
          Text(
            isFree ? "Free" : "$prefix$value",
            style: TextStyle(
              fontVariations: <FontVariation>[
                FontVariation('wght', isBold ? 800 : 400),
              ],
              color: isFree ? Colors.green : AppColors.cardTextprime,
              fontFamily: 'Satoshi',
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    // final foodProvider = Provider.of<FoodProvider>(context);
    MediaQueryData mediaQueryData = MediaQuery.of(context);

    final bottomInset =
        mediaQueryData.padding.bottom + kBottomNavigationBarHeight;

    final hasPreorderSlots = cartProvider.slotTypeExists("PREORDER");
    final hasDeliverySlots = cartProvider.slotTypeExists("DELIVERY");

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await cartProvider.fetchUserCart(context);
          },
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomScrollView(
                  slivers: <Widget>[
                    SliverToBoxAdapter(child: const SizedBox(height: 30)),
                    SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: 40),
                      sliver: SliverAppBar(
                        floating: true,
                        // pinned: true,
                        backgroundColor: const Color.fromARGB(0, 255, 255, 255),
                        scrolledUnderElevation: 0,
                        flexibleSpace: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Cart",
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                fontSize: 24,
                                fontVariations: const <FontVariation>[
                                  FontVariation('wght', 800),
                                ],
                                color: AppColors.topBarTitle,
                                fontFamily: 'Satoshi',
                              ),
                            ),
                            Consumer<FoodProvider>(
                              builder: (context, canteenProvider, _) {
                                return Text(
                                  "Queue: ${0}",
                                  style: TextStyle(
                                    fontSize: 18,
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
                      sliver: Consumer<CartProvider>(
                        builder: (context, cartProvider, _) {
                          final cartItems = cartProvider.userCartItems;
                          if (cartItems.isEmpty) {
                            return SliverToBoxAdapter(
                              child: SizedBox(
                                height: mediaQueryData.size.height * 0.7,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        'assets/icons/icons8-shopping-cart-96.png',
                                        width: 90,
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        "no food in cart",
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
                            delegate: SliverChildBuilderDelegate((
                              context,
                              index,
                            ) {
                              return CartCard(cartItem: cartItems[index]);
                            }, childCount: cartItems.length),
                          );
                        },
                      ),
                    ),

                    SliverToBoxAdapter(child: const SizedBox(height: 7)),
                    // Slot Buttons
                    if (cartProvider.userCartItems.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // --- Button Row ---
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  // DINE IN — always visible
                                  FilterButton(
                                    label: "Dine In",
                                    isSelected: selectedFilter == "DineIn",
                                    onTap: () {
                                      if (selectedFilter == "DineIn") return;
                                      setState(() {
                                        selectedFilter = "DineIn";
                                        cartProvider.setOrderMode("dineIn");
                                        cartProvider.setSelectedSlotId(-1);
                                        cartProvider.handleSlotSwitch(
                                          -1,
                                          context,
                                        );
                                      });
                                    },
                                  ),

                                  // PREORDER — disabled if no slots exist
                                  FilterButton(
                                    label: "PreOrder",
                                    isSelected: selectedFilter == "PreOrder",
                                    onTap: hasPreorderSlots
                                        ? () {
                                            if (selectedFilter == "PreOrder")
                                              return;
                                            setState(() {
                                              selectedFilter = "PreOrder";
                                              cartProvider.setOrderMode(
                                                "preOrder",
                                              );
                                            });
                                          }
                                        : null,
                                  ),

                                  // DELIVERY — disabled if no slots exist
                                  FilterButton(
                                    label: "Delivery",
                                    isSelected: selectedFilter == "Delivery",
                                    onTap: hasDeliverySlots
                                        ? () {
                                            if (selectedFilter == "Delivery")
                                              return;
                                            setState(() {
                                              selectedFilter = "Delivery";
                                              cartProvider.setOrderMode(
                                                "delivery",
                                              );
                                            });
                                          }
                                        : null,
                                  ),
                                ],
                              ),

                              const SizedBox(height: 7),

                              // --- Slot List ---
                              Visibility(
                                visible:
                                    selectedFilter == "PreOrder" ||
                                    selectedFilter == "Delivery",
                                child: Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children:
                                      (selectedFilter == "PreOrder" ||
                                          selectedFilter == "Delivery")
                                      ? cartProvider.slots
                                            .where(
                                              (slot) =>
                                                  slot.slotType.toUpperCase() ==
                                                  (selectedFilter == "Delivery"
                                                      ? "DELIVERY"
                                                      : "PREORDER"),
                                            )
                                            .map((slot) {
                                              final isSelected =
                                                  cartProvider.selectedSlotId ==
                                                  slot.id;
                                              return ChoiceChip(
                                                key: ValueKey(slot.id),
                                                selected: isSelected,
                                                onSelected: (_) {
                                                  setState(() {
                                                    cartProvider
                                                        .setSelectedSlotId(
                                                          slot.id,
                                                        );
                                                    cartProvider
                                                        .handleSlotSwitch(
                                                          slot.id,
                                                          context,
                                                        );
                                                  });
                                                },
                                                label: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      slot.name,
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontVariations:
                                                            const <
                                                              FontVariation
                                                            >[
                                                              FontVariation(
                                                                'wght',
                                                                500,
                                                              ),
                                                            ],
                                                        color: isSelected
                                                            ? Colors.white
                                                            : Colors.black,
                                                        fontFamily: 'Satoshi',
                                                      ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      'Get at ${slot.deliveryTime}',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        fontVariations:
                                                            const <
                                                              FontVariation
                                                            >[
                                                              FontVariation(
                                                                'wght',
                                                                400,
                                                              ),
                                                            ],
                                                        color: isSelected
                                                            ? Colors.white
                                                            : Colors.black,
                                                        fontFamily: 'Satoshi',
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                backgroundColor:
                                                    Colors.grey[200],
                                                selectedColor: Colors.black,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                labelPadding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 6,
                                                    ),
                                                elevation: isSelected ? 3 : 0,
                                              );
                                            })
                                            .toList()
                                      : [],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    SliverToBoxAdapter(child: const SizedBox(height: 15)),
                    // Notes
                    if (cartProvider.userCartItems.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsetsGeometry.symmetric(horizontal: 40),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Any Note or Instruction?",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontVariations: const <FontVariation>[
                                    FontVariation('wght', 400),
                                  ],
                                  fontFamily: 'Satoshi',
                                  color: const Color.fromARGB(
                                    255,
                                    143,
                                    143,
                                    143,
                                  ),
                                ),
                              ),
                              SizedBox(height: 5),
                              TextField(
                                style: TextStyle(
                                  fontSize: 12,
                                  fontVariations: <FontVariation>[
                                    FontVariation('wght', 500),
                                  ],
                                  color: Colors.white,
                                  fontFamily: 'Satoshi',
                                ),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: AppColors.surfaceTheme,
                                  isDense: true,

                                  disabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                      color: AppColors.surfaceBorder,
                                      width: 2,
                                    ),
                                  ),

                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                      color: AppColors.surfaceBorder,
                                      width: 2,
                                    ),
                                  ),

                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                      color: Colors.blue,
                                      width: 2,
                                    ),
                                  ),

                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 10,
                                    horizontal: 12,
                                  ),
                                ),
                                onChanged: (value) {
                                  cartProvider.setOrderNote(value);
                                },
                              ),
                            ],
                          ),
                        ),
                      ),

                    SliverToBoxAdapter(child: const SizedBox(height: 15)),
                    if (cartProvider.userCartItems.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 40),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Something more?",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontVariations: const <FontVariation>[
                                    FontVariation('wght', 400),
                                  ],
                                  fontFamily: 'Satoshi',
                                  color: const Color.fromARGB(
                                    255,
                                    255,
                                    255,
                                    255,
                                  ),
                                ),
                              ),
                              Material(
                                color: AppColors.cardText,
                                borderRadius: BorderRadius.circular(12),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  splashColor: Colors.white.withOpacity(0.3),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => MenuPage(),
                                      ),
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Icon(Icons.add, color: Colors.white),
                                        // SizedBox(width: 8),
                                        Text(
                                          "Add Now",
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontVariations:
                                                const <FontVariation>[
                                                  FontVariation('wght', 500),
                                                ],
                                            fontFamily: 'Satoshi',
                                            color: AppColors.buttonText,
                                          ),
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

                    SliverToBoxAdapter(child: const SizedBox(height: 30)),

                    if (cartProvider.userCartItems.isNotEmpty)
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 25),
                        sliver: Builder(
                          builder: (context) {
                            final foodIds = extractField(
                              cartProvider.foodItems,
                              (i) => i.id,
                            );

                            final cartFoodIds = extractField(
                              cartProvider.userCartItems,
                              (i) => i.foodId,
                            );

                            final selected = pickRandomElements(
                              foodIds,
                              cartFoodIds,
                            );

                            final finalFoodItem = cartProvider.foodItems
                                .where((p) => selected.contains(p.id))
                                .toList();

                            return SliverList(
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                return FoodCard(food: finalFoodItem[index]);
                              }, childCount: finalFoodItem.length),
                            );
                          },
                        ),
                      ),

                    SliverToBoxAdapter(child: const SizedBox(height: 30)),
                    // Total Price
                    if (cartProvider.userCartItems.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Container(
                          margin: EdgeInsetsGeometry.symmetric(horizontal: 44),
                          child: Column(
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(8),
                                splashColor: Colors.grey.withOpacity(
                                  0.2,
                                ), // drop effect
                                onTap: () {
                                  showModalBottomSheet(
                                    context: context,
                                    backgroundColor: AppColors.card,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(16),
                                      ),
                                    ),
                                    builder: (context) {
                                      return Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: const [
                                                Icon(
                                                  Icons.receipt_long,
                                                  size: 20,
                                                  color:
                                                      AppColors.cardTextprime,
                                                ),
                                                SizedBox(width: 8),
                                                Text(
                                                  "Bill Summary",
                                                  style: TextStyle(
                                                    fontSize: 18,
                                                    fontVariations:
                                                        const <FontVariation>[
                                                          FontVariation(
                                                            'wght',
                                                            700,
                                                          ),
                                                        ],
                                                    color:
                                                        AppColors.cardTextprime,
                                                    fontFamily: 'Satoshi',
                                                  ),
                                                ),
                                              ],
                                            ),
                                            // const Divider(height: 10),
                                            SizedBox(height: 15),

                                            _buildRow(
                                              "Item Total",
                                              "₹",
                                              cartProvider.quotedCart!.subtotal,
                                            ),

                                            if (cartProvider.quotedCart != null)
                                              ...cartProvider
                                                  .quotedCart!
                                                  .charges
                                                  .map((charge) {
                                                    return _buildRow(
                                                      charge.label,
                                                      "₹",
                                                      charge.amount,
                                                      isFree: charge.free,
                                                    );
                                                  })
                                                  .toList(),

                                            SizedBox(height: 10),

                                            _buildRow(
                                              "Total Price",
                                              "₹",
                                              cartProvider
                                                  .quotedCart!
                                                  .grandTotal,
                                              isBold: true,
                                            ),
                                            SizedBox(height: bottomInset),
                                          ],
                                        ),
                                      );
                                    },
                                  );
                                },
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      "Total Price",
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontFamily: 'Satoshi',
                                        fontVariations: [
                                          FontVariation('wght', 600),
                                        ],
                                        color: AppColors.cardTextprime,
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        Text(
                                          "₹${cartProvider.quotedCart!.grandTotal}",
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontFamily: 'Satoshi',
                                            fontVariations: [
                                              FontVariation('wght', 600),
                                            ],
                                            color: AppColors.cardTextprime,
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        const Icon(
                                          Icons.arrow_forward_ios_rounded,
                                          size: 18,
                                          color: AppColors.cardTextprime,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 4),
                            ],
                          ),
                        ),
                      ),
                    SliverToBoxAdapter(child: const SizedBox(height: 40)),
                    if (Provider.of<CartProvider>(
                      context,
                    ).userCartItems.isNotEmpty)
                      SliverToBoxAdapter(child: const SizedBox(height: 72)),
                  ],
                ),
              ),

              if (cartProvider.userCartItems.isNotEmpty)
                Positioned(
                  bottom: 20,
                  left: 35,
                  right: 35,
                  child: Material(
                    color: Color.fromARGB(
                      255,
                      0,
                      0,
                      0,
                    ), // or any color you want
                    borderRadius: BorderRadius.circular(60),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(60),
                      onTap: () {
                        if (cartProvider.isOverLimit) {
                          final _errorMessage =
                              "Cart exceeds ₹${cartProvider.currentSlotLimit}. Reduce quantity.";

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(_errorMessage!),
                              duration: Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          return;
                        }
                        Provider.of<PaymentProvider>(
                          context,
                          listen: false,
                        ).payNow(context);
                      },
                      child: Container(
                        // padding: EdgeInsets.only(left: 30),
                        decoration: BoxDecoration(
                          color: (!cartProvider.isOverLimit)
                              ? AppColors.surfaceTheme
                              : const Color.fromARGB(255, 57, 71, 88),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(width: 1, color: Colors.black),
                        ),
                        child: Row(
                          // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 4,
                              child: Consumer<CartProvider>(
                                builder: (context, cartProvider, _) {
                                  return Text(
                                    "₹${cartProvider.quotedCart!.grandTotal}",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontVariations: const <FontVariation>[
                                        FontVariation('wght', 400),
                                      ],
                                      color: const Color.fromARGB(
                                        255,
                                        255,
                                        255,
                                        255,
                                      ),
                                      fontFamily: 'Satoshi',
                                    ),
                                  );
                                },
                              ),
                            ),
                            Expanded(
                              flex: 6,
                              child: Container(
                                // margin: EdgeInsets.only(left: 15),
                                padding: EdgeInsets.symmetric(
                                  // horizontal: 70,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  // color: const Color(0xFF262626),
                                  color: (!cartProvider.isOverLimit)
                                      ? AppColors.colorTheme
                                      : const Color.fromARGB(255, 0, 60, 128),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Pay Now",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontVariations: const <FontVariation>[
                                          FontVariation('wght', 700),
                                        ],
                                        // color: const Color.fromARGB(255, 255, 255, 255),
                                        color: AppColors.bodyText,
                                        fontFamily: 'Satoshi',
                                      ),
                                    ),
                                    // const SizedBox(width: 10),
                                    // Image.asset(
                                    //   "assets/icons/463px-UPI-Logo-vector.png",
                                    //   alignment: Alignment.center,
                                    //   // width: 40,
                                    //   height: 15,
                                    // ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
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

class FilterButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap; // make nullable

  const FilterButton({
    Key? key,
    required this.label,
    required this.isSelected,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = onTap == null;

    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 10),
        decoration: BoxDecoration(
          color: isDisabled
              ? Colors.grey.shade300
              : isSelected
              ? AppColors.cardText
              : Colors.white,
          border: Border.all(
            color: isDisabled
                ? Colors.grey.shade400
                : isSelected
                ? const Color(0xFFB74F00)
                : Colors.grey,
            width: 0,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontFamily: 'Satoshi',
            fontVariations: const [FontVariation('wght', 500)],
            color: isDisabled
                ? Colors.grey
                : isSelected
                ? Colors.white
                : Colors.black,
          ),
        ),
      ),
    );
  }
}

Widget _buildDropdownFor(String filter) {
  List<String> options;

  switch (filter) {
    case "Veg":
      options = ["Paneer", "Dal", "Mixed Veg"];
      break;
    case "Vegan":
      options = ["Tofu", "Salad", "Smoothie"];
      break;
    case "Jain":
      options = ["Jain Thali", "Dal Fry", "Rice"];
      break;
    default:
      options = [];
  }

  String? selectedOption;

  return StatefulBuilder(
    builder: (context, setState) => DropdownButton<String>(
      value: selectedOption,
      hint: Text("Select $filter Option"),
      isExpanded: true,
      items: options
          .map((opt) => DropdownMenuItem(value: opt, child: Text(opt)))
          .toList(),
      onChanged: (value) {
        setState(() {
          selectedOption = value;
        });
      },
    ),
  );
}

class SlotSelector extends StatefulWidget {
  final List<SlotItem> slots;
  final VoidCallback? onDone;

  const SlotSelector({Key? key, required this.slots, this.onDone})
    : super(key: key);

  @override
  State<SlotSelector> createState() => _SlotSelectorState();
}

class _SlotSelectorState extends State<SlotSelector> {
  int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final _cartProvider = Provider.of<CartProvider>(context, listen: false);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            "Select Your Slot",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              fontFamily: 'Satoshi',
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 25),

          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                "Slot",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Text(
                "Delivery Time",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Slot list
          Column(
            children: List.generate(widget.slots.length, (index) {
              final slot = widget.slots[index];
              final isSelected = selectedIndex == index;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _cartProvider.setSelectedSlotId(widget.slots[index].slotId);
                    selectedIndex = index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F1F1),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: isSelected
                          ? Colors.blueAccent
                          : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${slot.startTime} - ${slot.endTime}",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            slot.deliveryTime,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            height: 20,
                            width: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? Colors.blueAccent
                                    : Colors.grey,
                                width: 1.5,
                              ),
                              color: isSelected
                                  ? Colors.blueAccent
                                  : Colors.transparent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 25),

          // Done button
          GestureDetector(
            onTap: widget.onDone,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFD9D9D9),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Text(
                "Done",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small model for each slot
class SlotItem {
  final String startTime;
  final String endTime;
  final String deliveryTime;
  final int slotId;

  SlotItem({
    required this.startTime,
    required this.endTime,
    required this.deliveryTime,
    required this.slotId,
  });
}
