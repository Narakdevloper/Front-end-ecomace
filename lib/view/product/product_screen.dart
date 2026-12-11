import 'package:ecomace_app/view/add_to_cart/order_screen.dart';
import 'package:ecomace_app/models/categories_model.dart';
import 'package:ecomace_app/models/product_model.dart';
import 'package:ecomace_app/providers/add_to_cart/order_provider.dart';
import 'package:ecomace_app/providers/products/product_provider.dart';
import 'package:ecomace_app/providers/promotion_provider.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:ecomace_app/view/auth_screen/auth_widgets/auth_widget/stragged_entrance.dart';
import 'package:ecomace_app/view/product/product_detail_screen.dart';
import 'package:ecomace_app/view/product/product_widgets/app_header.dart';
import 'package:ecomace_app/view/product/product_widgets/category_chip.dart';
import 'package:ecomace_app/view/product/product_widgets/category_icon_row.dart';
import 'package:ecomace_app/view/product/product_widgets/feature_carousel.dart';
import 'package:ecomace_app/view/product/product_widgets/flashsale_header.dart';
import 'package:ecomace_app/view/product/product_widgets/product_card.dart';
import 'package:ecomace_app/view/product/product_widgets/product_search_field.dart';
import 'package:ecomace_app/view/product/product_widgets/special_offer_banner.dart';
import 'package:ecomace_app/core/navigation/page_transitions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _allCategoryId = -1;
  int _selectedCategoryId = _allCategoryId;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  static const String _featuredHeroPrefix = 'home-featured-';
  static const String _allProductsHeroPrefix = 'home-all-';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().fetchProducts();
      context.read<PromotionProvider>().fetchPromotions();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {});
  }

  static final _placeholderProduct = ProductModel(
    id: 0,
    name: 'Loading product name',
    stock: 0,
    description: null,
    price: 0,
    isAvailable: true,
    isFeatured: false,
    categoryId: 0,
    image: null,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  static final _placeholderCategory = CategoryModel(
    id: 0,
    name: 'Category',
    description: null,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
    products: const [],
  );

  // Search and orders are wired to existing home features. Profile navigation
  // remains a hook until a profile destination is connected. Nothing fake is wired in here.
  Future<void> _handleSearchTap() async {
    if (_scrollController.hasClients) {
      await _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
    if (mounted) _searchFocusNode.requestFocus();
  }

  void _handleOrdersTap() {
    Navigator.of(context).push(slideTo(const OrdersScreen()));
  }

  void _handleProfileTap() {
    // TODO: connect to existing profile logic/screen.
  }

  @override
  Widget build(BuildContext context) {
    AuthTheme.bindTo(context);
    final home = context.watch<ProductProvider>();
    final promotionState = context.watch<PromotionProvider>();
    final ordersCount = context.select<OrderProvider, int>(
      (provider) => provider.orders.length,
    );
    final isLoading =
        home.status == ProductStatus.loading ||
        home.status == ProductStatus.initial;

    final categories = isLoading
        ? List.generate(3, (_) => _placeholderCategory)
        : (home.data?.categories ?? []);

    // ✅ Featured: mixed across categories instead of one category after
    // another.
    final List<ProductModel> featured;
    if (isLoading) {
      featured = List.generate(4, (_) => _placeholderProduct);
    } else {
      final raw = home.data?.featuredProducts ?? <ProductModel>[];
      final distinctCategories = raw.map((p) => p.categoryId).toSet().length;

      if (raw.isNotEmpty && distinctCategories < 2 && categories.length > 1) {
        // The API only flagged products from ONE category as featured
        // (that's why only shoes showed up). Fall back to a mix from every
        // category. Delete this branch if you'd rather show exactly what
        // the API marks as featured.
        featured = _interleave(categories.map((c) => c.products))
            .take(10)
            .toList();
      } else {
        featured = _interleaveByCategory(raw);
      }
    }

    final searchQuery = _searchController.text.trim().toLowerCase();
    final showAll = _selectedCategoryId == _allCategoryId;

    final List<ProductModel> merged;
    if (isLoading) {
      merged = List.generate(6, (_) => _placeholderProduct);
    } else if (showAll || searchQuery.isNotEmpty) {
      // ✅ "All": take one product from each category in turn
      // (shoe, shirt, bag, watch, ... then repeat) instead of
      // 20 shoes followed by 20 shirts.
      merged = _interleave(categories.map((c) => c.products));
    } else {
      merged = categories
          .where((c) => c.id == _selectedCategoryId)
          .expand((c) => c.products)
          .toList();
    }

    final allProducts = isLoading
        ? merged
        : merged.where((product) {
            if (searchQuery.isEmpty) return true;
            final searchableText =
                '${product.name} ${product.description ?? ''}'.toLowerCase();
            return searchableText.contains(searchQuery);
          }).toList();

    if (home.status == ProductStatus.error) {
      return Scaffold(
        body: Center(child: Text(home.errorMessage ?? 'Something went wrong')),
      );
    }

    return Scaffold(
      backgroundColor: AuthTheme.scaffoldTint,
      body: Container(
        decoration: BoxDecoration(gradient: AuthTheme.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              // ── New reusable header (visual only, see app_header.dart) ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: AppHeader(
                  onSearchTap: _handleSearchTap,
                  onOrderTap: _handleOrdersTap,
                  orderCount: ordersCount,
                  onProfileTap: _handleProfileTap,
                ),
              ),
              Expanded(
                child: Skeletonizer(
                  enabled: isLoading,
                  child: ListView(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: [
                      // ── Search field replaces the old "Discover" title ──
                      StaggeredEntrance(
                        index: 0,
                        child: ProductSearchField(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (searchQuery.isEmpty) ...[
                        StaggeredEntrance(
                          index: 1,
                          child: SpecialOfferBanner(
                            promotions: promotionState.promotions,
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      if (categories.isNotEmpty && searchQuery.isEmpty) ...[
                        StaggeredEntrance(
                          index: 2,
                          child: Text(
                            'Category',
                            style: AuthTheme.heading.copyWith(fontSize: 16),
                          ),
                        ),
                        const SizedBox(height: 14),
                        StaggeredEntrance(
                          index: 3,
                          child: CategoryIconRow(
                            categories: categories,
                            selectedCategoryId: _selectedCategoryId,
                            // Tapping the active category again goes back
                            // to "All".
                            onTap: (id) => setState(
                              () => _selectedCategoryId =
                                  _selectedCategoryId == id
                                  ? _allCategoryId
                                  : id,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      if (featured.isNotEmpty && searchQuery.isEmpty) ...[
                        StaggeredEntrance(
                          index: 4,
                          child: Text(
                            'Top picks for you',
                            style: AuthTheme.heading.copyWith(fontSize: 15),
                          ),
                        ),
                        const SizedBox(height: 12),
                        StaggeredEntrance(
                          index: 5,
                          // ✅ ត្រូវប្រាកដថា FeaturedCarousel ទទួល heroPrefix ហើយបញ្ជូនបន្ត
                          // ទៅ ProductCard + ProductDetailScreen ខាងក្នុងវា (មើលកំណត់សម្គាល់ខាងក្រោម)
                          child: FeaturedCarousel(
                            products: featured,
                            heroPrefix: _featuredHeroPrefix,
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      if (searchQuery.isEmpty) ...[
                        StaggeredEntrance(
                          index: 6,
                          child: FlashSaleHeader(
                            endsAt: promotionState.promotions.isNotEmpty
                                ? promotionState.promotions.first.endsAt
                                : null,
                          ),
                        ),
                        const SizedBox(height: 12),
                        StaggeredEntrance(
                          index: 7,
                          child: SizedBox(
                            height: 36,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: categories.length + 1,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                if (index == 0) {
                                  return CategoryChip(
                                    label: 'All',
                                    isActive: showAll,
                                    onTap: () => setState(
                                      () =>
                                          _selectedCategoryId = _allCategoryId,
                                    ),
                                  );
                                }
                                final category = categories[index - 1];
                                return CategoryChip(
                                  label: category.name,
                                  isActive: _selectedCategoryId == category.id,
                                  onTap: () => setState(
                                    () => _selectedCategoryId = category.id,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                      StaggeredEntrance(
                        index: 8,
                        child: Text(
                          searchQuery.isEmpty
                              ? 'All products'
                              : 'Search results',
                          style: AuthTheme.body.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      StaggeredEntrance(
                        index: 9,
                        child: allProducts.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 36,
                                ),
                                child: Center(
                                  child: Text(
                                    'No products found',
                                    style: AuthTheme.subheading,
                                  ),
                                ),
                              )
                            : GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: allProducts.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      mainAxisSpacing: 12,
                                      crossAxisSpacing: 12,
                                      childAspectRatio: 0.72,
                                    ),
                                itemBuilder: (context, index) => ProductCard(
                                  product: allProducts[index],
                                  // ✅ prefix ខុសពី featured
                                  heroPrefix: _allProductsHeroPrefix,
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ProductDetailScreen(
                                        product: allProducts[index],
                                        // ✅ ត្រូវដូចគ្នានឹង ProductCard ខាងលើ ដើម្បីឲ្យ Hero ត្រូវគ្នា
                                        heroPrefix: _allProductsHeroPrefix,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ],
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

/// Round-robin merge: takes one product from each group in turn, so the
/// result alternates between groups (A1, B1, C1, A2, B2, C2, ...) instead
/// of listing every A, then every B, then every C.
List<ProductModel> _interleave(Iterable<List<ProductModel>> groups) {
  final lists = groups.where((g) => g.isNotEmpty).toList();
  final result = <ProductModel>[];
  var round = 0;

  while (true) {
    var addedAny = false;
    for (final group in lists) {
      if (round < group.length) {
        result.add(group[round]);
        addedAny = true;
      }
    }
    if (!addedAny) break;
    round++;
  }

  return result;
}

/// Groups a flat product list by categoryId, then interleaves the groups.
List<ProductModel> _interleaveByCategory(List<ProductModel> products) {
  final groups = <int, List<ProductModel>>{};
  for (final p in products) {
    groups.putIfAbsent(p.categoryId, () => []).add(p);
  }
  return _interleave(groups.values);
}
