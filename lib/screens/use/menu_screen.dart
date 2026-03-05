import 'package:canteenapp/data_models/food_model.dart';
import 'package:canteenapp/utils/colors_app.dart';
import 'package:flutter/material.dart';
import 'package:canteenapp/widgets/cards/card.dart';
import 'package:provider/provider.dart';
import 'package:canteenapp/providers/food_provider.dart';
import 'package:canteenapp/providers/cart_provider.dart';
import 'home_screen.dart';

import 'package:flutter/rendering.dart';

// import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

List<List<dynamic>> groupByCategory(List<dynamic> items) {
  final Map<String, List<dynamic>> grouped = {};
  for (var item in items) {
    grouped.putIfAbsent(item.category, () => []);
    grouped[item.category]!.add(item);
  }
  return grouped.values.toList();
}

class MenuPage extends StatefulWidget {
  final bool isSearch;
  const MenuPage({super.key, this.isSearch = false});

  @override
  State<MenuPage> createState() => _MenuPage();
}

class _MenuPage extends State<MenuPage> {
  final FocusNode _focusNode = FocusNode();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // final ItemScrollController itemScrollController = ItemScrollController();

  String searchQuery = '';
  Map<String, GlobalKey> categoryKeys = {};
  final GlobalKey _scrollableKey = GlobalKey();
  bool _didForceLayout = false;

  final Map<String, double> _categoryHeights = {};
  final Map<String, double> _categoryOffsets = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.isSearch) _focusNode.requestFocus();
      Provider.of<FoodProvider>(context, listen: false).fetchFoodData();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void recordHeight(String category, double height) {
    if (_categoryHeights[category] == height) return;

    _categoryHeights[category] = height;

    double runningOffset = 0;

    for (var entry in _categoryHeights.entries) {
      _categoryOffsets[entry.key] = runningOffset;
      runningOffset += entry.value;
    }

    debugPrint('--- CATEGORY SCROLL MAP ---');
    _categoryOffsets.forEach((key, value) {
      debugPrint('$key → $value px');
    });
    debugPrint('---------------------------');
  }

  Future<void> scrollToCategory(String category) async {
    if (!_categoryOffsets.containsKey(category)) return;

    final target = _categoryOffsets[category]!;

    await _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void _showCategoryList(List<String> categories) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceTheme,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      builder: (_) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        child: ListView.separated(
          shrinkWrap: true,
          itemCount: categories.length,
          separatorBuilder: (_, __) => Divider(color: AppColors.surfaceBorder),
          itemBuilder: (context, index) {
            final category = categories[index];
            return ListTile(
              title: Text(
                category,
                style: TextStyle(
                  fontSize: 18,
                  fontVariations: const <FontVariation>[
                    FontVariation('wght', 500),
                  ],
                  fontFamily: 'Satoshi',
                  color: Colors.white,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                scrollToCategory(category);
              },
            );
          },
        ),
      ),
    );
  }

  Consumer getList() {
    MediaQueryData mediaQueryData = MediaQuery.of(context);
    List<dynamic> reqFoodItems = [];
    List<Widget> reqList = [];

    return Consumer<FoodProvider>(
      builder: (context, foodProvider, _) {
        reqFoodItems = foodProvider.foodItems.where((item) {
          if (searchQuery == '') return true;
          return item.name.toLowerCase().contains(searchQuery);
        }).toList();

        categoryKeys.clear();
        List<List<dynamic>> groupedItems = groupByCategory(reqFoodItems);
        reqList = groupedItems.map((group) {
          if (group.isEmpty) return const SizedBox();
          final category = group[0].category;
          final key = GlobalKey();
          categoryKeys[category] = key;

          return LayoutBuilder(
            builder: (context, constraints) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                final renderBox = context.findRenderObject() as RenderBox?;
                if (renderBox != null && renderBox.hasSize) {
                  recordHeight(category, renderBox.size.height);
                }
              });

              return Column(
                key: key,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      category,
                      style: TextStyle(
                        fontSize: 18,
                        fontVariations: [FontVariation('wght', 600)],
                        fontFamily: 'Satoshi',
                        color: AppColors.cardText,
                      ),
                    ),
                  ),
                  ...group.map((foodItem) => FoodCard(food: foodItem)).toList(),
                  const SizedBox(height: 5),
                ],
              );
            },
          );
        }).toList();

        if (reqList.isEmpty) {
          return SliverToBoxAdapter(
            child: SizedBox(
              height: mediaQueryData.size.height * 0.6,
              child: Center(
                child: Text(
                  (reqFoodItems.isEmpty && searchQuery != '')
                      ? "no '${searchQuery}' available"
                      : "no food item available",
                  style: TextStyle(
                    fontSize: 16,
                    fontVariations: const <FontVariation>[
                      FontVariation('wght', 400),
                    ],
                    fontFamily: 'Satoshi',
                    color: const Color.fromARGB(255, 143, 143, 143),
                  ),
                ),
              ),
            ),
          );
        }
        // return SliverList(
        //   delegate: SliverChildListDelegate(
        //     reqList,
        //     addAutomaticKeepAlives: true,
        //     addRepaintBoundaries: true,
        //   ),
        // );
        return SliverToBoxAdapter(child: Column(children: reqList));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final foodProvider = Provider.of<FoodProvider>(context, listen: false);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await foodProvider.fetchFoodData();
          },
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomScrollView(
                  key: _scrollableKey, // <- add this
                  controller: _scrollController,
                  slivers: <Widget>[
                    const SliverToBoxAdapter(child: SizedBox(height: 30)),
                    SliverAppBar(
                      backgroundColor: Colors.transparent,
                      surfaceTintColor: const Color.fromARGB(
                        201,
                        255,
                        255,
                        255,
                      ),
                      floating: true,
                      leading: IconButton(
                        icon: Image.asset(
                          'assets/icons/iconmonstr-arrow-left-lined-96.png',
                          width: 25,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      flexibleSpace: Container(
                        padding: const EdgeInsets.only(
                          top: 15,
                          bottom: 15,
                          left: 30,
                        ),
                        margin: const EdgeInsets.only(left: 55, right: 15),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceTheme,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: TextField(
                          focusNode: _focusNode,
                          controller: _controller,
                          onChanged: (value) {
                            setState(() => searchQuery = value.toLowerCase());
                          },
                          style: TextStyle(
                            fontSize: 20,
                            fontVariations: const <FontVariation>[
                              FontVariation('wght', 500),
                            ],
                            fontFamily: 'Satoshi',
                            color: AppColors.bodyText,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppColors.surfaceTheme,
                            isCollapsed: true,
                            contentPadding: EdgeInsets.zero,
                            border: InputBorder.none,
                            hintText: 'Search',
                            hintStyle: TextStyle(
                              fontSize: 20,
                              color: AppColors.bodyText,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 10)),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 25),
                      sliver: getList(),
                    ),
                    if (Provider.of<CartProvider>(
                      context,
                    ).userCartItems.isNotEmpty)
                      const SliverToBoxAdapter(child: SizedBox(height: 80)),
                  ],
                ),
              ),

              // --- Go to Cart Button ---
              if (Provider.of<CartProvider>(context).userCartItems.isNotEmpty)
                Positioned(
                  bottom: 16,
                  left: 110,
                  right: 32,
                  child: Material(
                    color: AppColors.surfaceTheme,
                    borderRadius: BorderRadius.circular(15),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(15),
                      onTap: () {
                        Navigator.of(
                          context,
                        ).popUntil((route) => route.isFirst);
                        NavigationController.instance.setIndex(2);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 35,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceTheme,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: AppColors.surfaceBorder,
                            width: 0.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'assets/icons/icons8-cart-48.png',
                                  width: 20,
                                ),
                                const SizedBox(width: 20),
                                const Text(
                                  "Go to Cart",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontVariations: <FontVariation>[
                                      FontVariation('wght', 400),
                                    ],
                                    color: Colors.white,
                                    fontFamily: 'Satoshi',
                                  ),
                                ),
                              ],
                            ),
                            Image.asset(
                              'assets/icons/icons8-arrow-60.png',
                              width: 30,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

              // --- Menu Button (Triggers category list) ---
              // if (Provider.of<CartProvider>(context).userCartItems.isNotEmpty)
              Positioned(
                bottom: 16,
                left: 32,
                child: Material(
                  color: AppColors.surfaceTheme,
                  borderRadius: BorderRadius.circular(15),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(15),
                    onTap: () {
                      final categories = categoryKeys.keys.toList();
                      if (categories.isNotEmpty) _showCategoryList(categories);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceTheme,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: AppColors.surfaceBorder,
                          width: 0.5,
                        ),
                      ),
                      child: const Row(
                        children: [
                          Text(
                            "Menu",
                            style: TextStyle(
                              fontSize: 20,
                              fontVariations: <FontVariation>[
                                FontVariation('wght', 400),
                              ],
                              color: Colors.white,
                              fontFamily: 'Satoshi',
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
