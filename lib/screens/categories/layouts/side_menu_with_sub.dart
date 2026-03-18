import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/config.dart';
import '../../../common/constants.dart';
import '../../../generated/l10n.dart';
import '../../../models/app_model.dart';
import '../../../models/entities/index.dart';
import '../../../routes/flux_navigate.dart';
import '../../../widgets/common/flux_image.dart';

class SideMenuSubCategories extends StatefulWidget {
  static const String type = 'sideMenuWithSub';

  final List<Category>? categories;
  final Map<String, dynamic>? icons;

  const SideMenuSubCategories(this.categories, {this.icons});

  @override
  State<StatefulWidget> createState() => SideMenuSubCategoriesState();
}

class SideMenuSubCategoriesState extends State<SideMenuSubCategories> {
  int selectedIndex = 0;

  List<Category> getSubCategories(id) {
    return widget.categories!.where((o) => o.parent == id).toList();
  }

  Map<String, dynamic> getListIcons() {
    var icons = <String?, dynamic>{};
    for (var cat in widget.categories!) {
      if (cat.image != null && cat.image!.isNotEmpty) {
        icons[cat.id] = cat.image;
      }
    }
    return Map<String, dynamic>.from(icons);
  }

  List<Category> getListCategories() {
    var categories = <Category>[];
    for (var cat in widget.categories!) {
      if (cat.parent == '1') {
        if (cat.id == '250' ||
            cat.id == '251' ||
            cat.id == '252' ||
            cat.id == '253' ||
            cat.id == '254' ||
            cat.id == '255' ||
            cat.id == '256' ||
            cat.id == '257'){}else{ categories.add(cat);}
      }
    }
    return categories;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = Provider.of<AppModel>(context, listen: false).langCode;

    if (widget.categories == null) {
      return Container(
        child: kLoadingWidget(context),
      );
    }

    var _categories = getListCategories();
    var _icons = getListIcons();
    if (_categories.isEmpty) {
      return const SizedBox();
    }
    return Container(
      color: const Color(0xFFF6F6F6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            flex: 2,
            child: ListView.builder(
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedIndex = index;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6.0,
                      vertical: 16.0,
                    ),
                    decoration: BoxDecoration(
                      color: selectedIndex == index
                          ? Colors.white
                          : const Color(0xFFF9F9F9),
                      border: Border(
                        right: BorderSide(
                          color: lang == 'en' && selectedIndex == index
                              ? Colors.black
                              : Colors.black45,
                          width: lang == 'en' && selectedIndex == index
                              ? 3.0
                              : 0.5,
                        ),
                        left: BorderSide(
                          color: lang != 'en' && selectedIndex == index
                              ? Colors.black
                              : Colors.black45,
                          width: lang != 'en' && selectedIndex == index
                              ? 3.0
                              : 0.5,
                        ),
                        bottom: const BorderSide(
                          color: Colors.black45,
                          width: 0.5,
                        ),
                      ),
                    ),
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.secondary,
                            fontWeight: FontWeight.bold),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        duration: const Duration(milliseconds: 200),
                        child: Column(
                          children: [
                            Text(
                              _categories[index].name?.toUpperCase() ?? '',
                              style:
                                  Theme.of(context).textTheme.subtitle2!.apply(
                                        fontSizeFactor: 0.9,
                                      ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            flex: 7,
            child: GridSubCategory(
              getSubCategories(_categories[selectedIndex].id),
              widget.categories,
              parentCategory: _categories[selectedIndex],
              parentCategoryImage: kGridIconsCategories[
                      int.tryParse(_categories[selectedIndex].id!) ?? -1] ??
                  _icons[_categories[selectedIndex].id!],
              icons: _icons,
            ),
          ),
        ],
      ),
    );
  }
}

class GridSubCategory extends StatefulWidget {
  final List<Category> categories;
  final List<Category>? baseCategories;
  final Map<String, dynamic>? icons;

  final Category? parentCategory;
  final String? parentCategoryImage;

  const GridSubCategory(
    this.categories,
    this.baseCategories, {
    this.icons,
    this.parentCategory,
    this.parentCategoryImage,
  });

  @override
  _StateGridSubCategory createState() => _StateGridSubCategory();
}

class _StateGridSubCategory extends State<GridSubCategory> {
  List<Category> getSubSubCategories(id) {
    return widget.baseCategories!.where((o) => o.parent == id).toList();
  }

  List<bool> show = List.filled(1000, false);

  @override
  Widget build(BuildContext context) {
    final categories = widget.categories;

    // ignore: unnecessary_null_comparison
    if (categories == null) {
      return Container(
        child: kLoadingWidget(context),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.only(left: 12.0, top: 12.0, right: 12.0),
          child: Column(
            children: List<Widget>.generate(
              categories.length,
              (i) {
                var _subCategories = getSubSubCategories(categories[i].id);
                return Container(
                  decoration: const BoxDecoration(
                      color: Colors.white,
                      border:
                          Border(bottom: BorderSide(color: Colors.black45))),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            show[i] = !show[i];
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 8.0, horizontal: 14),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                flex: 2,
                                child: Text(
                                  categories[i].name!.toUpperCase(),
                                  style: Theme.of(context)
                                      .textTheme
                                      .caption!
                                      .apply(
                                        fontWeightDelta: 10,
                                      ),
                                  textAlign: TextAlign.start,
                                ),
                              ),
                              show[i]
                                  ? Expanded(
                                      flex: 1,
                                      child: GestureDetector(
                                        onTap: () => FluxNavigate.pushNamed(
                                          RouteList.backdrop,
                                          arguments: BackDropArguments(
                                            cateId: categories[i].id,
                                            cateName: categories[i].name,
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
                                    )
                                  : const SizedBox(),
                              const SizedBox(width: 8.0),
                              Icon(
                                show[i]
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                color: Colors.black,
                              ),
                            ],
                          ),
                        ),
                      ),
                      show[i]
                          ? Container(
                              color: Colors.white,
                              width: constraints.maxWidth - 16,
                              child: Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                children: List<Widget>.generate(
                                  _subCategories.length,
                                  (i) {
                                    final gridSize = (constraints.maxWidth) /
                                            kAdvanceConfig['GridCount'] -
                                        8 * kAdvanceConfig['GridCount'];
                                    return GestureDetector(
                                      onTap: () => FluxNavigate.pushNamed(
                                        RouteList.backdrop,
                                        arguments: BackDropArguments(
                                          cateId: _subCategories[i].id,
                                          cateName: _subCategories[i].name,
                                        ),
                                      ),
                                      child: Container(
                                        width: gridSize,
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 8,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 8.0),
                                          child: Column(
                                            children: <Widget>[
                                              Container(
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                      color: Colors.black45),
                                                  borderRadius:
                                                      const BorderRadius.all(
                                                    Radius.circular(10.0),
                                                  ),
                                                ),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  child: SizedBox(
                                                    width: gridSize,
                                                    height: gridSize,
                                                    child: FluxImage(
                                                      imageUrl:
                                                          'https://weserve-me.com${_subCategories[i]
                                                              .image!}',
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 8.0),
                                              Text(
                                                _subCategories[i]
                                                    .name!
                                                    .toUpperCase(),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .caption!
                                                    .apply(fontSizeFactor: 0.8),
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            )
                          : const SizedBox(),
                    ],
                  ),
                  // child: ListTileTheme(
                  //   contentPadding: const EdgeInsets.all(0),
                  //   dense: true,
                  //   horizontalTitleGap: 0.0,
                  //   minVerticalPadding: 0.0,
                  //   minLeadingWidth: 0,
                  //   child: ExpansionTile(
                  //     tilePadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 14),
                  //     childrenPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 14),
                  //     onExpansionChanged: (expanding) {
                  //       setState(() {
                  //         show[i] = expanding;
                  //       });
                  //     },
                  //     title:
                  //     Row(
                  //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //       crossAxisAlignment: CrossAxisAlignment.center,
                  //       children: [
                  //         Expanded(
                  //           flex: 2,
                  //           child: Text(
                  //             categories[i].name!.toUpperCase(),
                  //             style: Theme.of(context).textTheme.caption!.apply(
                  //                   fontWeightDelta: 10,
                  //                 ),
                  //             textAlign: TextAlign.start,
                  //           ),
                  //         ),
                  //         show[i]?Expanded(
                  //           flex: 1,
                  //           child: GestureDetector(
                  //             onTap: () => FluxNavigate.pushNamed(
                  //               RouteList.backdrop,
                  //               arguments: BackDropArguments(
                  //                 cateId: categories[i].id,
                  //                 cateName: categories[i].name,
                  //               ),
                  //             ),
                  //             child: Text(
                  //               S.of(context).viewAll,
                  //               style: TextStyle(
                  //                 fontSize: kIsWeb ? 16 : 12,
                  //                 fontWeight: FontWeight.w500,
                  //                 color: Theme.of(context).primaryColor,
                  //               ),
                  //               textAlign: TextAlign.end,
                  //             ),
                  //           ),
                  //         ):const SizedBox(),
                  //       ],
                  //     ),
                  //     children: [
                  //       Container(
                  //         color: Colors.white,
                  //         width: constraints.maxWidth - 16,
                  //         child: Wrap(
                  //             alignment: WrapAlignment.spaceBetween,
                  //             children: List<Widget>.generate(
                  //               _subCategories.length,
                  //               (i) {
                  //                 final gridSize = (constraints.maxWidth) /
                  //                         kAdvanceConfig['GridCount'] -
                  //                     8 * kAdvanceConfig['GridCount'];
                  //                 return GestureDetector(
                  //                   onTap: () => FluxNavigate.pushNamed(
                  //                     RouteList.backdrop,
                  //                     arguments: BackDropArguments(
                  //                       cateId: _subCategories[i].id,
                  //                       cateName: _subCategories[i].name,
                  //                     ),
                  //                   ),
                  //                   child: Container(
                  //                     width: gridSize,
                  //                     margin: const EdgeInsets.symmetric(
                  //                       horizontal: 8,
                  //                       vertical: 8,
                  //                     ),
                  //                     child: Padding(
                  //                       padding: const EdgeInsets.symmetric(
                  //                           vertical: 8.0),
                  //                       child: Column(
                  //                         children: <Widget>[
                  //                           Container(
                  //                             decoration:BoxDecoration(
                  //                               border: Border.all(color: Colors.black45),
                  //                               borderRadius: const BorderRadius.all(Radius.circular(10.0),),
                  //                             ),
                  //                             child: ClipRRect(
                  //                               borderRadius:
                  //                                   BorderRadius.circular(8),
                  //                               child: SizedBox(
                  //                                 width: gridSize,
                  //                                 height: gridSize,
                  //                                 child: FluxImage(
                  //                                   imageUrl:
                  //                                       _subCategories[i].image!,
                  //                                   fit: BoxFit.cover,
                  //                                 ),
                  //                               ),
                  //                             ),
                  //                           ),
                  //                           const SizedBox(height: 8.0),
                  //                           Text(
                  //                             _subCategories[i]
                  //                                 .name!
                  //                                 .toUpperCase(),
                  //                             style: Theme.of(context)
                  //                                 .textTheme
                  //                                 .caption!
                  //                                 .apply(fontSizeFactor: 0.8),
                  //                             textAlign: TextAlign.center,
                  //                           ),
                  //                         ],
                  //                       ),
                  //                     ),
                  //                   ),
                  //                 );
                  //               },
                  //             )),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                );
              },
            )..insertAll(
                0,
                [
                  if (widget.parentCategoryImage != null &&
                      widget.parentCategoryImage!.isNotEmpty)
                    GestureDetector(
                      onTap: _seeAllProduct,
                      child: SizedBox(
                        height: 100,
                        width: double.infinity,
                        child: ClipRRect(
                          borderRadius:
                              const BorderRadius.all(Radius.circular(10.0)),
                          child: FluxImage(
                            imageUrl: widget.parentCategoryImage!,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  if ((widget.parentCategoryImage != null &&
                          widget.parentCategoryImage!.isNotEmpty) &&
                      (categories.isEmpty))
                    Container(
                      margin: const EdgeInsets.only(top: 8.0),
                      padding: const EdgeInsets.all(4.0),
                      alignment: Alignment.centerRight,
                      child: InkResponse(
                        onTap: _seeAllProduct,
                        child: Text(
                          S.of(context).seeAll,
                          style: TextStyle(
                            fontSize: kIsWeb ? 18 : 14,
                            fontWeight: FontWeight.w500,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ),
                    ),
                  if ((widget.parentCategoryImage == null ||
                          widget.parentCategoryImage!.isEmpty) &&
                      (categories.isEmpty))
                    SizedBox(
                      height: constraints.maxHeight,
                      child: Center(
                        child: InkResponse(
                          onTap: _seeAllProduct,
                          child: Text(
                            S.of(context).seeAll,
                            style: TextStyle(
                              fontSize: kIsWeb ? 18 : 14,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if ((widget.parentCategoryImage != null &&
                          widget.parentCategoryImage!.isNotEmpty) &&
                      (categories.isNotEmpty))
                    Row(
                      children: [
                        Expanded(
                          child: InkResponse(
                            onTap: () => FluxNavigate.pushNamed(
                              RouteList.backdrop,
                              arguments: BackDropArguments(
                                cateId: widget.parentCategory?.id,
                                cateName: widget.parentCategory?.name,
                              ),
                            ),
                            child: Container(
                              padding: const EdgeInsets.only(
                                  left: 14.0,
                                  top: 20.0,
                                  right: 14.0,
                                  bottom: 12.0),
                              decoration: const BoxDecoration(
                                  borderRadius: BorderRadius.only(
                                    topRight: Radius.circular(10.0),
                                    topLeft: Radius.circular(10.0),
                                  ),
                                  color: Colors.white),
                              child: Text(
                                S.of(context).allProducts,
                                style: Theme.of(context).textTheme.caption!.apply(
                                      fontWeightDelta: 12,
                                    ),
                                textAlign: TextAlign.start,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(
                    height: 3.0,
                  ),
                ],
              ),
          ),
        );
      },
    );
  }

  void _seeAllProduct() {
    FluxNavigate.pushNamed(
      RouteList.backdrop,
      arguments: BackDropArguments(
        cateId: widget.parentCategory!.id,
        cateName: widget.parentCategory!.name,
      ),
    );
  }
}
