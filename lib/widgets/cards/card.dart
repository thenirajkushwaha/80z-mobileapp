import 'package:canteenapp/data_models/food_model.dart';
import 'package:canteenapp/data_models/cart_model.dart';
import 'package:canteenapp/providers/food_provider.dart';

import 'package:canteenapp/providers/cart_provider.dart';
import 'package:canteenapp/utils/colors_app.dart';
import 'package:provider/provider.dart';

import 'package:flutter/material.dart';

import 'package:intl/intl.dart';

class FoodCard extends StatefulWidget {
  final Food food;
  const FoodCard({super.key, required this.food});

  @override
  State<FoodCard> createState() => _FoodCard();
}

class _FoodCard extends State<FoodCard> {
  void countAction(int change) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    cartProvider.updateCart(
      foodId: widget.food.id,
      quantity:
          cartProvider.userCartItems
              .firstWhere(
                (item) => item.foodId == widget.food.id,
                orElse: () =>
                    CartItem(id: '0', foodId: widget.food.id, quantity: 0),
              )
              .quantity +
          change,
      context: context,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pixelRatio = MediaQuery.of(context).devicePixelRatio;
    return Container(
      margin: EdgeInsetsDirectional.symmetric(vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 0.5),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    widget.food.imageUrl,
                    height: 120,
                    width: 120,
                    cacheWidth: (120 * pixelRatio).toInt(),
                    cacheHeight: (120 * pixelRatio).toInt(),
                    fit: BoxFit.cover,
                  ),
                ),
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(left: 15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          widget.food.name,
                          style: TextStyle(
                            fontSize: 24,
                            fontVariations: const <FontVariation>[
                              FontVariation('wght', 700),
                            ],
                            color: AppColors.cardTextprime,
                            fontFamily: 'Satoshi',
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          widget.food.description!,
                          softWrap: true,
                          style: TextStyle(
                            fontSize: 12,
                            fontVariations: [FontVariation('wght', 500)],
                            color: Colors.white54,
                            fontFamily: 'Satoshi',
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          margin: EdgeInsets.only(top: 20, right: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "₹${widget.food.price}",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontVariations: const <FontVariation>[
                                    FontVariation('wght', 500),
                                  ],
                                  color: AppColors.cardPrice,
                                  fontFamily: 'Satoshi',
                                ),
                              ),
                              Consumer<CartProvider>(
                                builder: (context, cartProvider, child) {
                                  final currentCartItem = cartProvider
                                      .userCartItems
                                      .firstWhere(
                                        (item) => item.foodId == widget.food.id,
                                        orElse: () => CartItem(
                                          id: '0',
                                          foodId: widget.food.id,
                                          quantity: 0,
                                        ),
                                      );

                                  return currentCartItem.quantity == 0
                                      ? Material(
                                          color: AppColors.cardText,
                                          borderRadius: BorderRadius.circular(
                                            40,
                                          ),
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(
                                              40,
                                            ),
                                            onTap: () {
                                              countAction(1);
                                            },
                                            child: Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 4,
                                              ),
                                              child: Text(
                                                "Add",
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontVariations:
                                                      const <FontVariation>[
                                                        FontVariation(
                                                          'wght',
                                                          500,
                                                        ),
                                                      ],
                                                  color:
                                                      AppColors.cardTextprime,
                                                  fontFamily: 'Satoshi',
                                                ),
                                              ),
                                            ),
                                          ),
                                        )
                                      : Container(
                                          padding: EdgeInsets.all(2),
                                          decoration: BoxDecoration(
                                            color: AppColors.cardText,
                                            borderRadius: BorderRadius.circular(
                                              30,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Material(
                                                color: Colors.transparent,
                                                child: InkWell(
                                                  onTap: () => {
                                                    countAction(-1),
                                                  },
                                                  child: SizedBox(
                                                    width: 24,
                                                    height: 24,
                                                    child: Icon(
                                                      Icons.remove,
                                                      size: 18,
                                                      color: AppColors
                                                          .cardTextprime,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                    ),
                                                child: Text(
                                                  "${currentCartItem.quantity}",
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontVariations:
                                                        const <FontVariation>[
                                                          FontVariation(
                                                            'wght',
                                                            500,
                                                          ),
                                                        ],
                                                    color:
                                                        AppColors.cardTextprime,
                                                    fontFamily: 'Satoshi',
                                                  ),
                                                ),
                                              ),
                                              Material(
                                                color: Colors.transparent,
                                                child: InkWell(
                                                  onTap: () => {countAction(1)},
                                                  child: SizedBox(
                                                    width: 24,
                                                    height: 24,
                                                    child: Icon(
                                                      Icons.add,
                                                      size: 18,
                                                      color: AppColors
                                                          .cardTextprime,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // SizedBox(height: 14),
            // Row(
            //   crossAxisAlignment: CrossAxisAlignment.start,
            //   children: [
            //     Text(
            //       "Description: ",
            //       style: TextStyle(
            //         fontSize: 12,
            //         fontVariations: [FontVariation('wght', 700)],
            //         color: Colors.white70,
            //         fontFamily: 'Satoshi',
            //       ),
            //     ),
            //     Expanded(
            //       child: Text(
            //         widget.food.description!,
            //         softWrap: true,
            //         style: TextStyle(
            //           fontSize: 12,
            //           fontVariations: [FontVariation('wght', 500)],
            //           color: Colors.white54,
            //           fontFamily: 'Satoshi',
            //         ),
            //       ),
            //     ),
            //   ],
            // ),
          ],
        ),
      ),
    );
  }
}

class PreFoodCard extends StatelessWidget {
  final String foodId;

  const PreFoodCard({Key? key, required this.foodId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final foodProvider = Provider.of<FoodProvider>(context, listen: false);
    final Food food = foodProvider.foodItems.firstWhere((f) => f.id == foodId);

    if (food.name == "Unknown Item") {
      return Padding(
        padding: const EdgeInsets.all(12.0),
        child: Text(
          "Food item not found.",
          style: TextStyle(color: Colors.red, fontSize: 16),
        ),
      );
    }

    return FoodCard(food: food);
  }
}

class CartCard extends StatefulWidget {
  final CartItem cartItem;

  const CartCard({super.key, required this.cartItem});

  @override
  State<CartCard> createState() => _CartCard();
}

class _CartCard extends State<CartCard> {
  void countAction(int change) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    cartProvider.updateCart(
      foodId: widget.cartItem.foodId,
      quantity: widget.cartItem.quantity + change,
      context: context,
    );
  }

  void clearItem() {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    cartProvider.updateCart(foodId: widget.cartItem.foodId, quantity: 0);
  }

  @override
  Widget build(BuildContext context) {
    final pixelRatio = MediaQuery.of(context).devicePixelRatio;
    return Consumer<FoodProvider>(
      builder: (context, foodProvider, child) {
        final food = foodProvider.foodItems.firstWhere(
          (food) => food.id == widget.cartItem.foodId,
        );
        return Container(
          margin: EdgeInsetsDirectional.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.cardL1,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.black, width: 0.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 8,
                child: Container(
                  decoration: BoxDecoration(
                    // color: const Color(0xFFF9F9F9),
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(8, 8, 8, 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            food.imageUrl,
                            height: 70,
                            width: 70,
                            cacheWidth: (70 * pixelRatio).toInt(),
                            cacheHeight: (70 * pixelRatio).toInt(),
                            fit: BoxFit.cover,
                          ),
                        ),
                        Flexible(
                          child: Container(
                            width: MediaQuery.of(context).size.width * 0.3,
                            margin: const EdgeInsets.only(left: 15),
                            child: Text(
                              food.name,
                              style: TextStyle(
                                fontSize: 18,
                                fontVariations: const [
                                  FontVariation('wght', 700),
                                ],
                                color: AppColors.cardTextprime,
                                fontFamily: 'Satoshi',
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              softWrap: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Consumer<CartProvider>(
                        builder: (context, cartProvider, child) {
                          final currentCartItem = cartProvider.userCartItems
                              .firstWhere(
                                (item) => item.foodId == widget.cartItem.foodId,
                                orElse: () => CartItem(
                                  id: '0',
                                  foodId: widget.cartItem.foodId,
                                  quantity: 0,
                                ),
                              );

                          return currentCartItem.quantity == 0
                              ? Material(
                                  color: AppColors.cardText,
                                  borderRadius: BorderRadius.circular(40),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(40),
                                    onTap: () {
                                      countAction(1);
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 4,
                                      ),
                                      child: Text(
                                        "Add",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontVariations: const <FontVariation>[
                                            FontVariation('wght', 500),
                                          ],
                                          color: AppColors.cardTextprime,
                                          fontFamily: 'Satoshi',
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              : Container(
                                  padding: EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: AppColors.cardText,
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap: () => {countAction(-1)},
                                          child: SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: Icon(
                                              Icons.remove,
                                              size: 16,
                                              color: AppColors.cardTextprime,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                        child: Text(
                                          "${currentCartItem.quantity}",
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontVariations:
                                                const <FontVariation>[
                                                  FontVariation('wght', 500),
                                                ],
                                            color: AppColors.cardTextprime,
                                            fontFamily: 'Satoshi',
                                          ),
                                        ),
                                      ),
                                      Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap: () => {countAction(1)},
                                          child: SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: Icon(
                                              Icons.add,
                                              size: 16,
                                              color: AppColors.cardTextprime,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                        },
                      ),
                      // Container(
                      // margin: EdgeInsets.only(top:5),
                      // child:
                      const SizedBox(height: 5),
                      Text(
                        "₹${widget.cartItem.quantity * food.price}",
                        style: TextStyle(
                          fontSize: 18,
                          fontVariations: const <FontVariation>[
                            FontVariation('wght', 500),
                          ],
                          color: AppColors.cardTextprime,
                          fontFamily: 'Satoshi',
                        ),
                      ),
                      // ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class OrderCard extends StatefulWidget {
  final Order orderInstance;

  const OrderCard({super.key, required this.orderInstance});

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  bool isCollapsed = true;

  Container pickTheText(String state) {
    String text;
    Color color;

    state = state.toLowerCase();

    if (state == "placed" || state == "initiated") {
      text = "Processing";
      color = Color(0xFFFFBE1A);
    } else if (state == "ready") {
      text = "Ready";
      color = Color(0xFF89FF1A);
    } else if (state == "delivered") {
      text = "Delivered";
      color = Color(0xFF1AFF5B);
    } else if (state == "cancelled") {
      text = "Cancelled";
      color = Color.fromARGB(255, 255, 115, 115);
    } else {
      text = "";
      color = Color(0xFF89FF1A);
    }

    return Container(
      padding: EdgeInsets.symmetric(vertical: 2, horizontal: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(80),
        color: color,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontVariations: const <FontVariation>[FontVariation('wght', 600)],
          color: Colors.black,
          fontFamily: 'Satoshi',
        ),
      ),
    );
  }

  String getListText(List<OrderItem> foodOrderList) {
    return foodOrderList.map((item) => item.foodName).join(", ");
  }

  double getSum(List<OrderItem> foodOrderList) {
    return foodOrderList
        .map((item) => item.price * item.quantity)
        .fold(0, (a, b) => a + b);
  }

  Text getStandardText(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontVariations: const <FontVariation>[FontVariation('wght', 600)],
        color: AppColors.bodyText,
        fontFamily: 'DM Mono',
      ),
    );
  }

  List<Text> getTableList(
    List<OrderItem> foodOrderList,
    Function(OrderItem) selector,
  ) {
    return foodOrderList
        .map((item) => getStandardText(selector(item).toString()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.only(
        left: 20,
        top: 15,
        bottom: isCollapsed ? 15 : 5,
        right: 20,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceTheme,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.surfaceBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              pickTheText(widget.orderInstance.status),
              Text(
                DateFormat("dd MM yyyy HH:mm").format(
                  DateTime.parse(widget.orderInstance.createdAt).toLocal(),
                ),
                style: TextStyle(
                  fontSize: 14,
                  fontVariations: const <FontVariation>[
                    FontVariation('wght', 300),
                  ],
                  color: AppColors.bodyText,
                  fontFamily: 'DM Mono',
                ),
              ),
            ],
          ),

          SizedBox(height: 7),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "ID: ${widget.orderInstance.orderId}",
                style: TextStyle(
                  fontSize: 15,
                  fontVariations: const <FontVariation>[
                    FontVariation('wght', 700),
                  ],
                  color: AppColors.bodyText,
                  fontFamily: 'DM Mono',
                ),
              ),
              // if (isCollapsed)
              Text(
                (isCollapsed) ? "₹${getSum(widget.orderInstance.items)}" : "",
                style: TextStyle(
                  fontSize: 15,
                  fontVariations: const <FontVariation>[
                    FontVariation('wght', 700),
                  ],
                  color: AppColors.bodyText,
                  fontFamily: 'DM Mono',
                ),
              ),
            ],
          ),
          SizedBox(height: 7),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Mode: ${widget.orderInstance.mode}",
                style: TextStyle(
                  fontSize: 14,
                  fontVariations: const <FontVariation>[
                    FontVariation('wght', 300),
                  ],
                  color: AppColors.bodyText,
                  fontFamily: 'DM Mono',
                ),
              ),
              SizedBox(width: 20),
              Text(
                "Type: ${widget.orderInstance.type}",
                style: TextStyle(
                  fontSize: 14,
                  fontVariations: const <FontVariation>[
                    FontVariation('wght', 300),
                  ],
                  color: AppColors.bodyText,
                  fontFamily: 'DM Mono',
                ),
              ),
            ],
          ),
          SizedBox(height: 14),

          if (isCollapsed)
            GestureDetector(
              onTap: () {
                setState(() {
                  isCollapsed = false;
                });
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      getListText(widget.orderInstance.items),
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 14,
                        fontVariations: const <FontVariation>[
                          FontVariation('wght', 700),
                        ],
                        color: AppColors.bodyText,
                        fontFamily: 'DM Mono',
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.keyboard_arrow_down_rounded, size: 25),
                    onPressed: () {
                      setState(() {
                        isCollapsed = false;
                      });
                    },
                    padding: EdgeInsets.all(0),
                  ),
                ],
              ),
            )
          else
            Column(
              children: [
                Container(
                  padding: EdgeInsets.only(bottom: 10),
                  margin: EdgeInsets.only(bottom: 10, left: 7, right: 7),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Color(0x82ACACAC), width: 1),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          getStandardText('Qty'),
                          ...getTableList(
                            widget.orderInstance.items,
                            (item) => item.quantity,
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          getStandardText('Items'),
                          ...getTableList(
                            widget.orderInstance.items,
                            (item) => item.foodName,
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          getStandardText('Price'),
                          ...getTableList(
                            widget.orderInstance.items,
                            (item) => "₹${item.price * item.quantity}",
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.only(left: 20),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 19, 23, 29),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          Image.asset("assets/image/zEq01.png", width: 32),
                          Container(
                            margin: EdgeInsets.only(left: 15),
                            padding: EdgeInsets.symmetric(
                              horizontal: 25,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(255, 196, 126, 6),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              "Paid",
                              style: TextStyle(
                                fontSize: 14,
                                fontVariations: const <FontVariation>[
                                  FontVariation('wght', 500),
                                ],
                                color: AppColors.cardTextprime,
                                fontFamily: 'Satoshi',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    getStandardText("₹${getSum(widget.orderInstance.items)}"),
                  ],
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      isCollapsed = true;
                    });
                  },
                  icon: Icon(Icons.keyboard_arrow_up_rounded),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
