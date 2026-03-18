import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../../common/constants.dart';
import '../../common/tools.dart';
import '../../generated/l10n.dart';
import '../../models/banner_model.dart';
import '../../models/index.dart';
import '../../routes/flux_navigate.dart';
import '../../screens/cart/cart_screen.dart';
import '../../services/index.dart';
import 'banner/banner_animate_items.dart';
import 'banner/banner_group_items.dart';
import 'banner/banner_slider.dart';
import 'blog/blog_grid.dart';
import 'brand/brand_layout.dart';
import 'button/button.dart';
import 'category/category_icon.dart';
import 'category/category_image.dart';
import 'category/category_menu_with_products.dart';
import 'category/category_text.dart';
import 'config/brand_config.dart';
import 'config/index.dart';
import 'divider/divider.dart';
import 'header/header_search.dart';
import 'header/header_text.dart';
import 'instagram_story/instagram_story.dart';
import 'logo/logo.dart';
import 'product/product_list_simple.dart';
import 'product/product_recent_placeholder.dart';
import 'slider_testimonial/index.dart';
import 'spacer/spacer.dart';
import 'story/index.dart';
import 'testimonial/index.dart';
import 'video/index.dart';

class DynamicLayout extends StatelessWidget {
  final config;
  final bool cleanCache;

  const DynamicLayout({this.config, this.cleanCache = false});

  @override
  Widget build(BuildContext context) {
    final appModel = Provider.of<AppModel>(context, listen: true);
    final brand = Provider.of<BrandsModel>(context, listen: true);
    final banner = Provider.of<BannerModel>(context, listen: true);
    final category = Provider.of<CategoryModel>(context, listen: true);

    switch (config['layout']) {
      case 'logo':
        final themeConfig = appModel.themeConfig;
        return Logo(
          config: LogoConfig.fromJson(config),
          logo: themeConfig.logo,
          totalCart:
              Provider.of<CartModel>(context, listen: true).totalCartQuantity,
          notificationCount:
              Provider.of<NotificationModel>(context).unreadCount,
          key: config['key'] != null ? Key(config['key']) : UniqueKey(),
          onSearch: () => Navigator.of(context).pushNamed(RouteList.homeSearch),
          onCheckout: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (BuildContext context) => Scaffold(
                  backgroundColor: Theme.of(context).backgroundColor,
                  body: const CartScreen(isModal: true),
                ),
                fullscreenDialog: true,
              ),
            );
          },
          onTapNotifications: () {
            Navigator.of(context).pushNamed(RouteList.notify);
          },
          onTapDrawerMenu: () => NavigateTools.onTapOpenDrawerMenu(context),
        );

      case 'header_text':
        return HeaderText(
          config: HeaderConfig.fromJson(config),
          onSearch: () => Navigator.of(context).pushNamed(RouteList.homeSearch),
          key: config['key'] != null ? Key(config['key']) : UniqueKey(),
        );

      case 'header_search':
        return HeaderSearch(
          config: HeaderConfig.fromJson(config),
          onSearch: () {
            Navigator.of(App.fluxStoreNavigatorKey.currentContext!)
                .pushNamed(RouteList.homeSearch);
          },
          key: config['key'] != null ? Key(config['key']) : UniqueKey(),
        );

      case 'featuredVendors':
        return Services().widget.renderFeatureVendor(config);

      case 'category':
        if (config['type'] == 'image') {
          return CategoryImages(
            config: CategoryConfig.fromJson(config),
            key: config['key'] != null ? Key(config['key']) : UniqueKey(),
          );
        }
        return Consumer<CategoryModel>(builder: (context, model, child) {
          var _config = CategoryConfig.fromJson(config);
          var _listCategoryName =
              model.categoryList.map((key, value) => MapEntry(key, value.name));
          void _onShowProductList(CategoryItemConfig item) {
            FluxNavigate.pushNamed(
              RouteList.backdrop,
              arguments: BackDropArguments(
                config: item.jsonData,
                data: item.data,
              ),
            );
          }

          if (config['type'] == 'menuWithProducts') {
            return CategoryMenuWithProducts(
              config: _config,
              listCategoryName: _listCategoryName,
              onShowProductList: _onShowProductList,
              key: config['key'] != null ? Key(config['key']) : UniqueKey(),
            );
          }

          if (config['type'] == 'text') {
            return CategoryTexts(
              config: _config,
              listCategoryName: _listCategoryName,
              onShowProductList: _onShowProductList,
              key: config['key'] != null ? Key(config['key']) : UniqueKey(),
            );
          }

          return CategoryIcons(
            config: _config,
            listCategoryName: _listCategoryName,
            onShowProductList: _onShowProductList,
            key: config['key'] != null ? Key(config['key']) : UniqueKey(),
          );
        });

      case 'bannerAnimated':
        if (kIsWeb) return const SizedBox();
        return BannerAnimated(
          config: BannerConfig.fromJson(config),
          key: config['key'] != null ? Key(config['key']) : UniqueKey(),
        );

      case 'bannerImage':
        if (config['isSlider'] == true) {
          return BannerSlider(
              config: BannerConfig.fromJson(config),
              onTap: (itemConfig) {
                NavigateTools.onTapNavigateOptions(
                  context: context,
                  config: itemConfig,
                );
              },
              key: config['key'] != null ? Key(config['key']) : UniqueKey());
        }

        return BannerGroupItems(
          config: BannerConfig.fromJson(config),
          onTap: (itemConfig) {
            NavigateTools.onTapNavigateOptions(
              context: context,
              config: itemConfig,
            );
          },
          key: config['key'] != null ? Key(config['key']) : UniqueKey(),
        );

      case 'mostFamous':
        Future<List<Product>?> getProductFromCategory() async {
          var _service = Services();
          final products = await _service.api
              .fetchProductsByCategory(categoryId: 251, page: 1);
          return products;
        }
        var _category = Category(false);
        if (category.allCategories != null) {
          _category = category.allCategories!.firstWhere(
                  (element) => element.id == '251',
              orElse: () => Category(false));
        }
        if (_category.isActive!) {
          return FutureBuilder<List<Product>?>(
            future: getProductFromCategory(),
            builder: (context, products) {
              if (!products.hasData) {
                return const SizedBox();
              }
              if (products.data!.isEmpty) {
                return const SizedBox();
              }
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          S.of(context).mostFamous,
                          style: Theme.of(context).textTheme.headline6,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15.0),
                          child: GestureDetector(
                            onTap: () => FluxNavigate.pushNamed(
                              RouteList.backdrop,
                              arguments: BackDropArguments(
                                cateId: _category.id,
                                cateName: _category.name,
                              ),
                            ),
                            child: Text(
                              S.of(context).viewAll,
                              style: TextStyle(
                                fontSize: kIsWeb ? 16 : 12,
                                fontWeight: FontWeight.w500,
                                color:
                                Theme.of(context).primaryColor,
                              ),
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 250,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: products.data!.length,
                        itemBuilder: (context, index) {
                          return Services().widget.renderProductCardView(
                            item: products.data![index],
                            width: 100,
                            config: ProductConfig.empty(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        } else {
          return const SizedBox();
        }

      case 'banner123':
        return ListenableProvider.value(
          value: brand,
          child: ListenableProvider.value(
            value: banner,
            child: Consumer<BrandsModel>(
              builder: (context, brands, child) {
                return Consumer<BannerModel>(
                  builder: (context, banners, child) {
                    if (banners.allBanners.isNotEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Column(
                          children: [
                            banners.allBanners[0].status == '1'
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 5.0),
                                    child: GestureDetector(
                                      onTap: () => FluxNavigate.pushNamed(
                                        RouteList.backdrop,
                                        arguments: BackDropArguments(
                                          brandId:
                                              banners.allBanners[0].brandId,
                                          brandName: brands.allBrands
                                              .firstWhere((element) =>
                                                  element.id ==
                                                  banners.allBanners[0].brandId)
                                              .name,
                                          brandImg:
                                              'https://weserve-me.com/media/${brands.allBrands.firstWhere((element) => element.id == banners.allBanners[0].brandId).thumbnail}',
                                        ),
                                      ),
                                      child: Center(
                                        child: Container(
                                          height: 150.0,
                                          decoration: const BoxDecoration(
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(10))),
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(10.0),
                                            child: Image.network(
                                              banners.allBanners[0].images[0],
                                              fit: BoxFit.fill,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : const SizedBox(),
                            banners.allBanners[1].status == '1' &&
                                    banners.allBanners[2].status == '1'
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 5.0),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () => FluxNavigate.pushNamed(
                                              RouteList.backdrop,
                                              arguments: BackDropArguments(
                                                brandId: banners
                                                    .allBanners[1].brandId,
                                                brandName: brands.allBrands
                                                    .firstWhere((element) =>
                                                        element.id ==
                                                        banners.allBanners[1]
                                                            .brandId)
                                                    .name,
                                                brandImg:
                                                    'https://weserve-me.com/media/${brands.allBrands.firstWhere((element) => element.id == banners.allBanners[1].brandId).thumbnail}',
                                              ),
                                            ),
                                            child: Center(
                                              child: Container(
                                                height: 100,
                                                decoration: const BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                10))),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10.0),
                                                  child: Image.network(
                                                    banners.allBanners[1]
                                                        .images[0],
                                                    fit: BoxFit.fill,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () => FluxNavigate.pushNamed(
                                              RouteList.backdrop,
                                              arguments: BackDropArguments(
                                                brandId: banners
                                                    .allBanners[2].brandId,
                                                brandName: brands.allBrands
                                                    .firstWhere((element) =>
                                                        element.id ==
                                                        banners.allBanners[2]
                                                            .brandId)
                                                    .name,
                                                brandImg:
                                                    'https://weserve-me.com/media/${brands.allBrands.firstWhere((element) => element.id == banners.allBanners[2].brandId).thumbnail}',
                                              ),
                                            ),
                                            child: Center(
                                              child: Container(
                                                height: 100,
                                                decoration: const BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                10))),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10.0),
                                                  child: Image.network(
                                                    banners.allBanners[2]
                                                        .images[0],
                                                    fit: BoxFit.fill,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : const SizedBox(),
                          ],
                        ),
                      );
                    } else {
                      return const SizedBox();
                    }
                  },
                );
              },
            ),
          ),
        );

      case 'mostSale':
        Future<List<Product>?> getProductFromCategory() async {
          var _service = Services();
          final products = await _service.api
              .fetchProductsByCategory(categoryId: 252, page: 1);
          return products;
        }
        var _category = Category(false);
        if (category.allCategories != null) {
          _category = category.allCategories!.firstWhere(
                  (element) => element.id == '252',
              orElse: () => Category(false));
        }
        if (_category.isActive!) {
          return FutureBuilder<List<Product>?>(
            future: getProductFromCategory(),
            builder: (context, products) {
              if (!products.hasData) {
                return const SizedBox();
              }
              if (products.data!.isEmpty) {
                return const SizedBox();
              }
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          S.of(context).mostSelling,
                          style: Theme.of(context).textTheme.headline6,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15.0),
                          child: GestureDetector(
                            onTap: () => FluxNavigate.pushNamed(
                              RouteList.backdrop,
                              arguments: BackDropArguments(
                                cateId: _category.id,
                                cateName: _category.name,
                              ),
                            ),
                            child: Text(
                              S.of(context).viewAll,
                              style: TextStyle(
                                fontSize: kIsWeb ? 16 : 12,
                                fontWeight: FontWeight.w500,
                                color:
                                Theme.of(context).primaryColor,
                              ),
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 250,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: products.data!.length,
                        itemBuilder: (context, index) {
                          return Services().widget.renderProductCardView(
                            item: products.data![index],
                            width: 100,
                            config: ProductConfig.empty(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        } else {
          return const SizedBox();
        }

      case 'banner456':
        return ListenableProvider.value(
          value: brand,
          child: Consumer<BrandsModel>(
            builder: (context, brands, child) {
              return ListenableProvider.value(
                value: banner,
                child: Consumer<BannerModel>(
                  builder: (context, banners, child) {
                    if (banners.allBanners.isNotEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Column(
                          children: [
                            banners.allBanners[3].status == '1'
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 5.0),
                                    child: GestureDetector(
                                      onTap: () => FluxNavigate.pushNamed(
                                        RouteList.backdrop,
                                        arguments: BackDropArguments(
                                          brandId:
                                              banners.allBanners[3].brandId,
                                          brandName: brands.allBrands
                                              .firstWhere((element) =>
                                                  element.id ==
                                                  banners.allBanners[3].brandId)
                                              .name,
                                          brandImg:
                                              'https://weserve-me.com/media/${brands.allBrands.firstWhere((element) => element.id == banners.allBanners[3].brandId).thumbnail}',
                                        ),
                                      ),
                                      child: Center(
                                        child: Container(
                                          height: 150.0,
                                          decoration: const BoxDecoration(
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(10))),
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(10.0),
                                            child: Image.network(
                                              banners.allBanners[3].images[0],
                                              fit: BoxFit.fill,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : const SizedBox(),
                            banners.allBanners[4].status == '1' &&
                                    banners.allBanners[5].status == '1'
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 5.0),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () => FluxNavigate.pushNamed(
                                              RouteList.backdrop,
                                              arguments: BackDropArguments(
                                                brandId: banners
                                                    .allBanners[4].brandId,
                                                brandName: brands.allBrands
                                                    .firstWhere((element) =>
                                                        element.id ==
                                                        banners.allBanners[4]
                                                            .brandId)
                                                    .name,
                                                brandImg:
                                                    'https://weserve-me.com/media/${brands.allBrands.firstWhere((element) => element.id == banners.allBanners[4].brandId).thumbnail}',
                                              ),
                                            ),
                                            child: Center(
                                              child: Container(
                                                height: 100,
                                                decoration: const BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                10))),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10.0),
                                                  child: Image.network(
                                                    banners.allBanners[4]
                                                        .images[0],
                                                    fit: BoxFit.fill,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () => FluxNavigate.pushNamed(
                                              RouteList.backdrop,
                                              arguments: BackDropArguments(
                                                brandId: banners
                                                    .allBanners[5].brandId,
                                                brandName: brands.allBrands
                                                    .firstWhere((element) =>
                                                        element.id ==
                                                        banners.allBanners[5]
                                                            .brandId)
                                                    .name,
                                                brandImg:
                                                    'https://weserve-me.com/media/${brands.allBrands.firstWhere((element) => element.id == banners.allBanners[5].brandId).thumbnail}',
                                              ),
                                            ),
                                            child: Center(
                                              child: Container(
                                                height: 100,
                                                decoration: const BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                10))),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10.0),
                                                  child: Image.network(
                                                    banners.allBanners[5]
                                                        .images[0],
                                                    fit: BoxFit.fill,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : const SizedBox(),
                          ],
                        ),
                      );
                    } else {
                      return const SizedBox();
                    }
                  },
                ),
              );
            },
          ),
        );

      case 'bestMakeups':
        Future<List<Product>?> getProductFromCategory() async {
          var _service = Services();
          final products = await _service.api
              .fetchProductsByCategory(categoryId: 253, page: 1);
          return products;
        }
        var _category = Category(false);
        if (category.allCategories != null) {
          _category = category.allCategories!.firstWhere(
                  (element) => element.id == '253',
              orElse: () => Category(false));
        }
        if (_category.isActive!) {
          return FutureBuilder<List<Product>?>(
            future: getProductFromCategory(),
            builder: (context, products) {
              if (!products.hasData) {
                return const SizedBox();
              }
              if (products.data!.isEmpty) {
                return const SizedBox();
              }
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          S.of(context).bestMakeup,
                          style: Theme.of(context).textTheme.headline6,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15.0),
                          child: GestureDetector(
                            onTap: () => FluxNavigate.pushNamed(
                              RouteList.backdrop,
                              arguments: BackDropArguments(
                                cateId: _category.id,
                                cateName: _category.name,
                              ),
                            ),
                            child: Text(
                              S.of(context).viewAll,
                              style: TextStyle(
                                fontSize: kIsWeb ? 16 : 12,
                                fontWeight: FontWeight.w500,
                                color:
                                Theme.of(context).primaryColor,
                              ),
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 250,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: products.data!.length,
                        itemBuilder: (context, index) {
                          return Services().widget.renderProductCardView(
                            item: products.data![index],
                            width: 100,
                            config: ProductConfig.empty(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        } else {
          return const SizedBox();
        }

      case 'banner789':
        return ListenableProvider.value(
          value: brand,
          child: Consumer<BrandsModel>(
            builder: (context, brands, child) {
              return ListenableProvider.value(
                value: banner,
                child: Consumer<BannerModel>(
                  builder: (context, banners, child) {
                    if (banners.allBanners.isNotEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Column(
                          children: [
                            banners.allBanners[6].status == '1'
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 5.0),
                                    child: GestureDetector(
                                      onTap: () => FluxNavigate.pushNamed(
                                        RouteList.backdrop,
                                        arguments: BackDropArguments(
                                          brandId:
                                              banners.allBanners[6].brandId,
                                          brandName: brands.allBrands
                                              .firstWhere((element) =>
                                                  element.id ==
                                                  banners.allBanners[6].brandId)
                                              .name,
                                          brandImg:
                                              'https://weserve-me.com/media/${brands.allBrands.firstWhere((element) => element.id == banners.allBanners[6].brandId).thumbnail}',
                                        ),
                                      ),
                                      child: Center(
                                        child: Container(
                                          height: 150.0,
                                          decoration: const BoxDecoration(
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(10))),
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(10.0),
                                            child: Image.network(
                                              banners.allBanners[6].images[0],
                                              fit: BoxFit.fill,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : const SizedBox(),
                            banners.allBanners[7].status == '1' &&
                                    banners.allBanners[8].status == '1'
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 5.0),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () => FluxNavigate.pushNamed(
                                              RouteList.backdrop,
                                              arguments: BackDropArguments(
                                                brandId: banners
                                                    .allBanners[7].brandId,
                                                brandName: brands.allBrands
                                                    .firstWhere((element) =>
                                                        element.id ==
                                                        banners.allBanners[7]
                                                            .brandId)
                                                    .name,
                                                brandImg:
                                                    'https://weserve-me.com/media/${brands.allBrands.firstWhere((element) => element.id == banners.allBanners[7].brandId).thumbnail}',
                                              ),
                                            ),
                                            child: Center(
                                              child: Container(
                                                height: 100,
                                                decoration: const BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                10))),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10.0),
                                                  child: Image.network(
                                                    banners.allBanners[7]
                                                        .images[0],
                                                    fit: BoxFit.fill,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () => FluxNavigate.pushNamed(
                                              RouteList.backdrop,
                                              arguments: BackDropArguments(
                                                brandId: banners
                                                    .allBanners[8].brandId,
                                                brandName: brands.allBrands
                                                    .firstWhere((element) =>
                                                        element.id ==
                                                        banners.allBanners[8]
                                                            .brandId)
                                                    .name,
                                                brandImg:
                                                    'https://weserve-me.com/media/${brands.allBrands.firstWhere((element) => element.id == banners.allBanners[8].brandId).thumbnail}',
                                              ),
                                            ),
                                            child: Center(
                                              child: Container(
                                                height: 100,
                                                decoration: const BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                10))),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10.0),
                                                  child: Image.network(
                                                    banners.allBanners[8]
                                                        .images[0],
                                                    fit: BoxFit.fill,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : const SizedBox(),
                          ],
                        ),
                      );
                    } else {
                      return const SizedBox();
                    }
                  },
                ),
              );
            },
          ),
        );

      case 'bestDevices':
        Future<List<Product>?> getProductFromCategory() async {
          var _service = Services();
          final products = await _service.api
              .fetchProductsByCategory(categoryId: 256, page: 1);
          return products;
        }
        var _category = Category(false);
        if (category.allCategories != null) {
          _category = category.allCategories!.firstWhere(
                  (element) => element.id == '256',
              orElse: () => Category(false));
        }
        if (_category.isActive!) {
          return FutureBuilder<List<Product>?>(
            future: getProductFromCategory(),
            builder: (context, products) {
              if (!products.hasData) {
                return const SizedBox();
              }
              if (products.data!.isEmpty) {
                return const SizedBox();
              }
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          S.of(context).bestDevices,
                          style: Theme.of(context).textTheme.headline6,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15.0),
                          child: GestureDetector(
                            onTap: () => FluxNavigate.pushNamed(
                              RouteList.backdrop,
                              arguments: BackDropArguments(
                                cateId: _category.id,
                                cateName: _category.name,
                              ),
                            ),
                            child: Text(
                              S.of(context).viewAll,
                              style: TextStyle(
                                fontSize: kIsWeb ? 16 : 12,
                                fontWeight: FontWeight.w500,
                                color:
                                Theme.of(context).primaryColor,
                              ),
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 250,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: products.data!.length,
                        itemBuilder: (context, index) {
                          return Services().widget.renderProductCardView(
                            item: products.data![index],
                            width: 100,
                            config: ProductConfig.empty(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        } else {
          return const SizedBox();
        }

      case 'banner101112':
        return ListenableProvider.value(
          value: brand,
          child: Consumer<BrandsModel>(
            builder: (context, brands, child) {
              return ListenableProvider.value(
                value: banner,
                child: Consumer<BannerModel>(
                  builder: (context, banners, child) {
                    if (banners.allBanners.isNotEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Column(
                          children: [
                            banners.allBanners[9].status == '1'
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 5.0),
                                    child: GestureDetector(
                                      onTap: () => FluxNavigate.pushNamed(
                                        RouteList.backdrop,
                                        arguments: BackDropArguments(
                                          brandId:
                                              banners.allBanners[9].brandId,
                                          brandName: brands.allBrands
                                              .firstWhere((element) =>
                                                  element.id ==
                                                  banners.allBanners[9].brandId)
                                              .name,
                                          brandImg:
                                              'https://weserve-me.com/media/${brands.allBrands.firstWhere((element) => element.id == banners.allBanners[9].brandId).thumbnail}',
                                        ),
                                      ),
                                      child: Center(
                                        child: Container(
                                          height: 150.0,
                                          decoration: const BoxDecoration(
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(10))),
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(10.0),
                                            child: Image.network(
                                              banners.allBanners[9].images[0],
                                              fit: BoxFit.fill,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : const SizedBox(),
                            banners.allBanners[10].status == '1' &&
                                    banners.allBanners[11].status == '1'
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 5.0),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () => FluxNavigate.pushNamed(
                                              RouteList.backdrop,
                                              arguments: BackDropArguments(
                                                brandId: banners
                                                    .allBanners[10].brandId,
                                                brandName: brands.allBrands
                                                    .firstWhere((element) =>
                                                        element.id ==
                                                        banners.allBanners[10]
                                                            .brandId)
                                                    .name,
                                                brandImg:
                                                    'https://weserve-me.com/media/${brands.allBrands.firstWhere((element) => element.id == banners.allBanners[10].brandId).thumbnail}',
                                              ),
                                            ),
                                            child: Center(
                                              child: Container(
                                                height: 100,
                                                decoration: const BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                10))),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10.0),
                                                  child: Image.network(
                                                    banners.allBanners[10]
                                                        .images[0],
                                                    fit: BoxFit.fill,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () => FluxNavigate.pushNamed(
                                              RouteList.backdrop,
                                              arguments: BackDropArguments(
                                                brandId: banners
                                                    .allBanners[11].brandId,
                                                brandName: brands.allBrands
                                                    .firstWhere((element) =>
                                                        element.id ==
                                                        banners.allBanners[11]
                                                            .brandId)
                                                    .name,
                                                brandImg:
                                                    'https://weserve-me.com/media/${brands.allBrands.firstWhere((element) => element.id == banners.allBanners[11].brandId).thumbnail}',
                                              ),
                                            ),
                                            child: Center(
                                              child: Container(
                                                height: 100,
                                                decoration: const BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                10))),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10.0),
                                                  child: Image.network(
                                                    banners.allBanners[11]
                                                        .images[0],
                                                    fit: BoxFit.fill,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : const SizedBox(),
                          ],
                        ),
                      );
                    } else {
                      return const SizedBox();
                    }
                  },
                ),
              );
            },
          ),
        );

      case 'bestCare':
        Future<List<Product>?> getProductFromCategory() async {
          var _service = Services();
          final products = await _service.api
              .fetchProductsByCategory(categoryId: 254, page: 1);
          return products;
        }
        var _category = Category(false);
        if (category.allCategories != null) {
          _category = category.allCategories!.firstWhere(
                  (element) => element.id == '254',
              orElse: () => Category(false));
        }
        if (_category.isActive!) {
          return FutureBuilder<List<Product>?>(
            future: getProductFromCategory(),
            builder: (context, products) {
              if (!products.hasData) {
                return const SizedBox();
              }
              if (products.data!.isEmpty) {
                return const SizedBox();
              }
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          S.of(context).bestCare,
                          style: Theme.of(context).textTheme.headline6,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15.0),
                          child: GestureDetector(
                            onTap: () => FluxNavigate.pushNamed(
                              RouteList.backdrop,
                              arguments: BackDropArguments(
                                cateId: _category.id,
                                cateName: _category.name,
                              ),
                            ),
                            child: Text(
                              S.of(context).viewAll,
                              style: TextStyle(
                                fontSize: kIsWeb ? 16 : 12,
                                fontWeight: FontWeight.w500,
                                color:
                                Theme.of(context).primaryColor,
                              ),
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 250,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: products.data!.length,
                        itemBuilder: (context, index) {
                          return Services().widget.renderProductCardView(
                            item: products.data![index],
                            width: 100,
                            config: ProductConfig.empty(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        } else {
          return const SizedBox();
        }

      case 'banner131415':
        return ListenableProvider.value(
          value: brand,
          child: Consumer<BrandsModel>(
            builder: (context, brands, child) {
              return ListenableProvider.value(
                value: banner,
                child: Consumer<BannerModel>(
                  builder: (context, banners, child) {
                    if (banners.allBanners.isNotEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Column(
                          children: [
                            banners.allBanners[12].status == '1'
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 5.0),
                                    child: GestureDetector(
                                      onTap: () => FluxNavigate.pushNamed(
                                        RouteList.backdrop,
                                        arguments: BackDropArguments(
                                          brandId:
                                              banners.allBanners[12].brandId,
                                          brandName: brands.allBrands
                                              .firstWhere((element) =>
                                                  element.id ==
                                                  banners
                                                      .allBanners[12].brandId)
                                              .name,
                                          brandImg:
                                              'https://weserve-me.com/media/${brands.allBrands.firstWhere((element) => element.id == banners.allBanners[12].brandId).thumbnail}',
                                        ),
                                      ),
                                      child: Center(
                                        child: Container(
                                          height: 150.0,
                                          decoration: const BoxDecoration(
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(10))),
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(10.0),
                                            child: Image.network(
                                              banners.allBanners[12].images[0],
                                              fit: BoxFit.fill,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : const SizedBox(),
                            banners.allBanners[13].status == '1' &&
                                    banners.allBanners[14].status == '1'
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 5.0),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () => FluxNavigate.pushNamed(
                                              RouteList.backdrop,
                                              arguments: BackDropArguments(
                                                brandId: banners
                                                    .allBanners[13].brandId,
                                                brandName: brands.allBrands
                                                    .firstWhere((element) =>
                                                        element.id ==
                                                        banners.allBanners[13]
                                                            .brandId)
                                                    .name,
                                                brandImg:
                                                    'https://weserve-me.com/media/${brands.allBrands.firstWhere((element) => element.id == banners.allBanners[13].brandId).thumbnail}',
                                              ),
                                            ),
                                            child: Center(
                                              child: Container(
                                                height: 100,
                                                decoration: const BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                10))),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10.0),
                                                  child: Image.network(
                                                    banners.allBanners[13]
                                                        .images[0],
                                                    fit: BoxFit.fill,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () => FluxNavigate.pushNamed(
                                              RouteList.backdrop,
                                              arguments: BackDropArguments(
                                                brandId: banners
                                                    .allBanners[14].brandId,
                                                brandName: brands.allBrands
                                                    .firstWhere((element) =>
                                                        element.id ==
                                                        banners.allBanners[14]
                                                            .brandId)
                                                    .name,
                                                brandImg:
                                                    'https://weserve-me.com/media/${brands.allBrands.firstWhere((element) => element.id == banners.allBanners[14].brandId).thumbnail}',
                                              ),
                                            ),
                                            child: Center(
                                              child: Container(
                                                height: 100,
                                                decoration: const BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                10))),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10.0),
                                                  child: Image.network(
                                                    banners.allBanners[14]
                                                        .images[0],
                                                    fit: BoxFit.fill,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : const SizedBox(),
                          ],
                        ),
                      );
                    } else {
                      return const SizedBox();
                    }
                  },
                ),
              );
            },
          ),
        );

      case 'newest':
        Future<List<Product>?> getProductFromCategory() async {
          var _service = Services();
          final products = await _service.api
              .fetchProductsByCategory(categoryId: 257, page: 1);
          return products;
        }
        var _category = Category(false);
        if (category.allCategories != null) {
          _category = category.allCategories!.firstWhere(
                  (element) => element.id == '257',
              orElse: () => Category(false));
        }
        if (_category.isActive!) {
          return FutureBuilder<List<Product>?>(
            future: getProductFromCategory(),
            builder: (context, products) {
              if (!products.hasData) {
                return const SizedBox();
              }
              if (products.data!.isEmpty) {
                return const SizedBox();
              }
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          S.of(context).newest,
                          style: Theme.of(context).textTheme.headline6,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15.0),
                          child: GestureDetector(
                            onTap: () => FluxNavigate.pushNamed(
                              RouteList.backdrop,
                              arguments: BackDropArguments(
                                cateId: _category.id,
                                cateName: _category.name,
                              ),
                            ),
                            child: Text(
                              S.of(context).viewAll,
                              style: TextStyle(
                                fontSize: kIsWeb ? 16 : 12,
                                fontWeight: FontWeight.w500,
                                color:
                                Theme.of(context).primaryColor,
                              ),
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 250,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: products.data!.length,
                        itemBuilder: (context, index) {
                          return Services().widget.renderProductCardView(
                            item: products.data![index],
                            width: 100,
                            config: ProductConfig.empty(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        } else {
          return const SizedBox();
        }

      case 'blog':
        return BlogGrid(
          config: BlogConfig.fromJson(config),
          key: config['key'] != null ? Key(config['key']) : UniqueKey(),
        );

      case 'video':
        return VideoLayout(
          config: config,
          key: config['key'] != null ? Key(config['key']) : UniqueKey(),
        );

      case 'story':
        return StoryWidget(
          config: config,
          onTapStoryText: (cfg) {
            NavigateTools.onTapNavigateOptions(context: context, config: cfg);
          },
        );

      case 'recentView':
        if (Config().isBuilder) {
          return ProductRecentPlaceholder();
        }
        return Services().widget.renderHorizontalListItem(config);
      case 'fourColumn':
      case 'threeColumn':
      case 'twoColumn':
      case 'staggered':
      case 'saleOff':
      case 'card':
      case 'listTile':
        return Services()
            .widget
            .renderHorizontalListItem(config, cleanCache: cleanCache);

      /// New product layout style.
      case 'largeCardHorizontalListItems':
      case 'largeCard':
        return Services().widget.renderLargeCardHorizontalListItems(config);
      case 'simpleVerticalListItems':
      case 'simpleList':
        return SimpleVerticalProductList(
          config: ProductConfig.fromJson(config),
          key: config['key'] != null ? Key(config['key']) : UniqueKey(),
        );

      case 'brand':
        return BrandLayout(
          config: BrandConfig.fromJson(config),
        );

      /// FluxNews
      case 'sliderList':
        return Services().widget.renderSliderList(config);
      case 'sliderItem':
        return Services().widget.renderSliderItem(config);

      case 'geoSearch':
        return Services().widget.renderGeoSearch(config);
      case 'divider':
        return DividerLayout(
          config: DividerConfig.fromJson(config),
          key: config['key'] != null ? Key(config['key']) : UniqueKey(),
        );
      case 'spacer':
        return SpacerLayout(
          config: SpacerConfig.fromJson(config),
          key: config['key'] != null ? Key(config['key']) : UniqueKey(),
        );
      case 'button':
        return ButtonLayout(
          config: ButtonConfig.fromJson(config),
          key: config['key'] != null ? Key(config['key']) : UniqueKey(),
        );
      case 'testimonial':
        return TestimonialLayout(
          config: TestimonialConfig.fromJson(config),
          key: config['key'] != null ? Key(config['key']) : UniqueKey(),
        );
      case 'sliderTestimonial':
        return SliderTestimonial(
          config: SliderTestimonialConfig.fromJson(config),
          key: config['key'] != null ? Key(config['key']) : UniqueKey(),
        );
      case 'instagramStory':
        return InstagramStory(
          config: InstagramStoryConfig.fromJson(config),
          key: config['key'] != null ? Key(config['key']) : UniqueKey(),
        );
      default:
        return const SizedBox();
    }
  }
}
