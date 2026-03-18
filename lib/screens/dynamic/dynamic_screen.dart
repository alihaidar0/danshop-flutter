import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../common/config.dart';
import '../../common/constants.dart';
import '../../common/enums/load_state.dart';
import '../../generated/l10n.dart';
import '../../models/brands_model.dart';
import '../../models/entities/back_drop_arguments.dart';
import '../../routes/flux_navigate.dart';
import '../../widgets/common/flux_image.dart';
import '../base_screen.dart';
import '../common/app_bar_mixin.dart';

class DynamicScreen extends StatefulWidget {
  final String? previewKey;
  final configs;

  const DynamicScreen({this.configs, this.previewKey});

  @override
  State<StatefulWidget> createState() {
    return DynamicScreenState();
  }
}

class DynamicScreenState extends BaseScreen<DynamicScreen>
    with AutomaticKeepAliveClientMixin<DynamicScreen>, AppBarMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    printLog('[Home] dispose');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    printLog('[Brands Screen] build');
    final brand = Provider.of<BrandsModel>(context);
    return Scaffold(
      backgroundColor: Theme.of(context).backgroundColor,
      body: ListenableProvider.value(
        value: brand,
        child: Consumer<BrandsModel>(
          builder: (context, value, child) {
            if (value.state == FSLoadState.loading) {
              return kLoadingWidget(context);
            }

            if (value.brands == []) {
              return Container(
                width: double.infinity,
                height: double.infinity,
                alignment: Alignment.center,
                child: Text(S.of(context).dataEmpty),
              );
            }

            var brands = value.allBrands;
            return SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 16.0),
                    child: Text(
                      S.of(context).allBrands,
                      style: Theme.of(context)
                          .textTheme
                          .headline5!
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: List.generate(
                          brands.length,
                          (index) {
                            return GestureDetector(
                              onTap: () => FluxNavigate.pushNamed(
                                RouteList.backdrop,
                                arguments: BackDropArguments(
                                  brandId: brands[index].id,
                                  brandName: brands[index].name,
                                  brandImg:  'https://weserve-me.com/media/${brands[index].thumbnail}',
                                ),
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 7),
                                margin: const EdgeInsets.symmetric(vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  boxShadow: [
                                    BoxShadow(
                                        color: Theme.of(context)
                                            .focusColor
                                            .withOpacity(0.1),
                                        blurRadius: 5,
                                        offset: const Offset(0, 2)),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.all(
                                          Radius.circular(3.0)),
                                      child: FluxImage(
                                        width: 40,
                                        height: 40,
                                        imageUrl:
                                            'https://weserve-me.com/media/${brands[index].thumbnail}',
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    const SizedBox(width: 15),
                                    Text(brands[index].name!),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}