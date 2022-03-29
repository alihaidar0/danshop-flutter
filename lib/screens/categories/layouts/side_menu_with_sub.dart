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
        categories.add(cat);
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          flex: 3,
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
                    vertical: 12.0,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    border: Border(
                      right: BorderSide(
                        color: lang == 'ar' && selectedIndex == index
                            ? Colors.black
                            : Colors.black26,
                        width: lang == 'ar' && selectedIndex == index ? 3.0 : 0.5,
                      ),
                      left: BorderSide(
                        color: lang != 'ar' && selectedIndex == index
                            ? Colors.black
                            : Colors.black26,
                        width: lang != 'ar' && selectedIndex == index ? 3.0 : 0.5,
                      ),
                      bottom: const BorderSide(
                        color: Colors.black26,
                        width: 0.5,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: 4.0,
                      left: 6,
                    ),
                    child: AnimatedDefaultTextStyle(
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.secondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      duration: const Duration(milliseconds: 200),
                      child: Text(_categories[index].name?.toUpperCase() ?? ''),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Expanded(
          flex: 7,
          child: Padding(
            padding: const EdgeInsets.only(top: 8.0),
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
        ),
      ],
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Column(
              children: List<Widget>.generate(
                categories.length,
                (i) {
                  var _subCategories = getSubSubCategories(categories[i].id);
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            categories[i].name!.toUpperCase(),
                            style: Theme.of(context).textTheme.caption!.apply(
                                  fontSizeFactor: 0.9,
                                  fontWeightDelta: 10,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          GestureDetector(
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
                                fontSize: kIsWeb ? 18 : 14,
                                fontWeight: FontWeight.w500,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          )
                        ],
                      ),
                      children: [
                        SizedBox(
                          width: constraints.maxWidth - 16,
                          child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              children: List<Widget>.generate(
                                _subCategories.length,
                                (i) {
                                  final gridSize =
                                      (constraints.maxWidth - 16.0) /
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
                                        horizontal: 4,
                                        vertical: 8,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 8.0),
                                        child: Column(
                                          children: <Widget>[
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              child: SizedBox(
                                                width: gridSize,
                                                height: gridSize,
                                                child: FluxImage(
                                                    imageUrl: _subCategories[i]
                                                        .image!),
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
                                                  .apply(fontSizeFactor: 0.9),
                                              textAlign: TextAlign.center,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              )),
                        ),
                      ],
                    ),
                  );
                },
              )..insertAll(
                  0,
                  [
                    if (widget.parentCategoryImage != null &&
                        widget.parentCategoryImage!.isNotEmpty)
                      GestureDetector(
                        onTap: _seeAllProduct,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxHeight: 150.0,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(12.0)),
                                  child: FluxImage(
                                    imageUrl: widget.parentCategoryImage!,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ],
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
                  ],
                ),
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
