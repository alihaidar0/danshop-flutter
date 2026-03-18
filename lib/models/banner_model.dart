import 'package:flutter/cupertino.dart';
import 'package:inspireui/utils/logs.dart';
import 'package:provider/provider.dart';
import '../../../common/enums/load_state.dart';
import '../../../services/index.dart';
import '../app.dart';
import 'app_model.dart';
import 'entities/product.dart';



class BannerModel extends ChangeNotifier {

  final _services = Services();

  String? message;

  FSLoadState _state = FSLoadState.loaded;
  FSLoadState get state => _state;

  final List<Product> _allBanners = [];
  List<Product> get allBanners => _allBanners;

  bool _isDisposed = false;

  void _updateState(state) {
    _state = state;
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future<List<Product>> getBanners() async {
    printLog('[Banner] getBanners');
    _updateState(FSLoadState.loading);
    final products =
        await _services.api.fetchProductBySku(
          lang: Provider.of<AppModel>(App.fluxStoreNavigatorKey.currentContext!, listen: false).langCode,) ?? [];
    if (products.isNotEmpty) {
      _allBanners.addAll(products);
      _updateState(FSLoadState.loaded);
    } else {
      _updateState(FSLoadState.noData);
    }
    return products;
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
