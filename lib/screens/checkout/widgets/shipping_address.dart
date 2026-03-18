import 'package:collection/collection.dart' show IterableExtension;

// import 'package:country_pickers/country.dart' as picker_country;
// import 'package:country_pickers/country_pickers.dart' as picker;
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import 'package:provider/provider.dart';

import '../../../common/config.dart';
import '../../../common/constants.dart';
import '../../../generated/l10n.dart';
import '../../../models/index.dart'
    show Address, CartModel, Country, User, UserModel;
import '../../../services/index.dart';
import '../../../widgets/common/place_picker.dart';
import '../choose_address_screen.dart';

class ShippingAddress extends StatefulWidget {
  final Function? onNext;
  final GlobalKey<ScaffoldState> scaffoldKey;

  const ShippingAddress({this.onNext, required this.scaffoldKey});

  @override
  _ShippingAddressState createState() => _ShippingAddressState();
}

class _ShippingAddressState extends State<ShippingAddress> {
  // final _formKey = GlobalKey<FormState>();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _blockController = TextEditingController();
  final TextEditingController _zipController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _apartmentController = TextEditingController();

  final _lastNameNode = FocusNode();
  final _phoneNode = FocusNode();
  final _emailNode = FocusNode();
  final _cityNode = FocusNode();
  final _streetNode = FocusNode();
  final _blockNode = FocusNode();
  final _zipNode = FocusNode();
  final _stateNode = FocusNode();
  final _countryNode = FocusNode();
  final _apartmentNode = FocusNode();

  Address? address;
  List<Country>? countries = [];
  List<dynamic> states = [];
  List<bool> select = List.filled(1000, false);

  List<Address?> listAddress = [];
  var selectedAddress;
  User? user;
  bool isLoading = true;

  @override
  void dispose() {
    _cityController.dispose();
    _streetController.dispose();
    _blockController.dispose();
    _zipController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _apartmentController.dispose();

    _lastNameNode.dispose();
    _phoneNode.dispose();
    _emailNode.dispose();
    _cityNode.dispose();
    _streetNode.dispose();
    _blockNode.dispose();
    _zipNode.dispose();
    _stateNode.dispose();
    _countryNode.dispose();
    _apartmentNode.dispose();

    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    selectedAddress = null;
    Future.delayed(
      Duration.zero,
      () async {
        final addressValue =
            await Provider.of<CartModel>(context, listen: false).getAddress();
        // ignore: unnecessary_null_comparison
        if (addressValue != null) {
          setState(() {
            address = addressValue;
            _cityController.text = address?.city ?? '';
            _streetController.text = address?.street ?? '';
            _zipController.text = address?.zipCode ?? '';
            _stateController.text = address?.state ?? '';
            _blockController.text = address?.block ?? '';
            _apartmentController.text = address?.apartment ?? '';
          });
        } else {
          var user = Provider.of<UserModel>(context, listen: false).user;
          setState(() {
            address = Address(country: kPaymentConfig['DefaultCountryISOCode']);
            if (kPaymentConfig['DefaultStateISOCode'] != null) {
              address!.state = kPaymentConfig['DefaultStateISOCode'];
            }
            _countryController.text = address!.country!;
            _stateController.text = address!.state!;
            if (user != null) {
              address!.firstName = user.firstName;
              address!.lastName = user.lastName;
              address!.email = user.email;
            }
          });
        }
        countries = await Services().widget.loadCountries();
        var country = countries!.firstWhereOrNull((element) =>
            element.id == address!.country || element.code == address!.country);
        if (country == null) {
          if (countries!.isNotEmpty) {
            country = countries![0];
            address!.country = countries![0].code;
          } else {
            country = Country.fromConfig(address!.country, null, null, []);
          }
        } else {
          address!.country = country.code;
          address!.countryId = country.id;
        }
        _countryController.text = country.code!;
        if (mounted) {
          setState(() {});
        }
        states = await Services().widget.loadStates(country);
        if (mounted) {
          setState(() {});
        }
      },
    );
    WidgetsBinding.instance!
        .addPostFrameCallback((_) => afterFirstLayout(context));
  }

  Future<void> updateState(Address? address) async {
    setState(() {
      _cityController.text = address?.city ?? '';
      _streetController.text = address?.street ?? '';
      _zipController.text = address?.zipCode ?? '';
      _stateController.text = address?.state ?? '';
      _countryController.text = address?.country ?? '';
      this.address?.country = address?.country ?? '';
      _apartmentController.text = address?.apartment ?? '';
      _blockController.text = address?.block ?? '';
    });
  }

  bool checkToSave() {
    final storage = LocalStorage(LocalStorageKey.address);
    var _list = <Address>[];
    try {
      var data = storage.getItem('data');
      if (data != null) {
        for (var item in (data as List)) {
          final add = Address.fromLocalJson(item);
          _list.add(add);
        }
      }
      for (var local in _list) {
        if (local.city != _cityController.text) continue;
        if (local.street != _streetController.text) continue;
        if (local.zipCode != _zipController.text) continue;
        if (local.state != _stateController.text) continue;
        showDialog(
          context: context,
          useRootNavigator: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(S.of(context).yourAddressExistYourLocal),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    S.of(context).ok,
                    style: TextStyle(color: Theme.of(context).primaryColor),
                  ),
                )
              ],
            );
          },
        );
        return false;
      }
    } catch (err) {
      printLog(err);
    }
    return true;
  }

  Future<void> getDataFromLocal() async {
    final storage = LocalStorage(LocalStorageKey.address);
    var _list = <Address?>[];
    try {
      final ready = await storage.ready;
      if (ready) {
        var data = storage.getItem('data');
        if (data != null) {
          for (var item in data as List) {
            final add = Address.fromLocalJson(item);
            _list.add(add);
          }
        }
      }
      setState(() {
        listAddress = _list;
      });
    } catch (_) {}
  }

  Future<void> getDataFromNetwork() async {
    try {
      var result = await Services().api.getCustomerInfo(user!.id)!;

      if (result['billing'] != null) {
        listAddress.add(result['billing']);
      }
    } catch (err) {
      printLog(err);
    }
  }

  void removeData(int index) {
    final storage = LocalStorage(LocalStorageKey.address);
    try {
      var data = storage.getItem('data');
      if (data != null) {
        (data as List).removeAt(index);
      }
      storage.setItem('data', data);
    } catch (_) {}
    getDataFromLocal();
  }

  void afterFirstLayout(BuildContext context) {
    getDataFromLocal();
    final loggedIn = Provider.of<UserModel>(context, listen: false).loggedIn;
    if (loggedIn) {
      getUserInfo().then((_) async {
        await getDataFromNetwork();
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
      });
    } else {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> getUserInfo() async {
    final storage = injector<LocalStorage>();
    final userJson = storage.getItem(kLocalKey['userInfo']!);
    if (userJson != null) {
      final user = await Services().api.getUserInfo(userJson['cookie']);
      if (user != null) {
        user.isSocial = userJson['isSocial'] ?? false;
        setState(() {
          this.user = user;
        });
      }
    }
  }

  Future<void> saveDataToLocal() async {
    final storage = LocalStorage(LocalStorageKey.address);
    var _list = <Address?>[];
    _list.add(address);
    try {
      final ready = await storage.ready;
      if (ready) {
        var data = storage.getItem('data');
        if (data != null) {
          var _data = data as List;
          for (var item in _data) {
            final add = Address.fromLocalJson(item);
            _list.add(add);
          }
        }
        await storage.setItem(
            'data',
            _list.map((item) {
              return item!.toJsonEncodable();
            }).toList());
        await showDialog(
            context: context,
            useRootNavigator: false,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text(S.of(context).youHaveBeenSaveAddressYourLocal),
                actions: <Widget>[
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      S.of(context).ok,
                      style: TextStyle(color: Theme.of(context).primaryColor),
                    ),
                  )
                ],
              );
            });
      }
    } catch (err) {
      printLog(err);
    }
  }

  String? validateEmail(String value) {
    var valid = RegExp(
            r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(value);
    if (valid) {
      return null;
    }
    return 'The E-mail Address must be a valid email address.';
  }

  Widget convertToCard(BuildContext context, Address address) {
    final s = S.of(context);
    return Wrap(
      children: <Widget>[
        Text(
          '${s.streetName}:  ',
          style: TextStyle(color: Theme.of(context).primaryColor),
        ),
        Text(address.street.toString()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5.0),
          child: Text(
            ',',
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
        ),
        Text(
          '${s.city}:  ',
          style: TextStyle(color: Theme.of(context).primaryColor),
        ),
        Text(address.city.toString()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5.0),
          child: Text(
            ',',
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
        ),
        Text(
          '${s.stateProvince}:  ',
          style: TextStyle(color: Theme.of(context).primaryColor),
        ),
        Text(address.state.toString()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5.0),
          child: Text(
            ',',
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
        ),
        Text(
          '${s.country}:  ',
          style: TextStyle(color: Theme.of(context).primaryColor),
        ),
        Text(address.country.toString()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5.0),
          child: Text(
            ',',
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
        ),
        Text(
          '${s.zipCode}:  ',
          style: TextStyle(color: Theme.of(context).primaryColor),
        ),
        Text(address.zipCode.toString()),
      ],
    );
  }

  Widget _renderBillingAddress() {
    if (user == null || user!.billing == null) {
      return const SizedBox();
    }
    final userFullName =
        '${user!.billing!.firstName ?? ''} ${user!.billing!.lastName ?? ''}'
            .trim();
    return GestureDetector(
      onTap: () {
        // final add = Address(
        //     firstName: (user!.billing!.firstName?.isNotEmpty ?? false)
        //         ? user!.billing!.firstName
        //         : user!.firstName,
        //     lastName: (user!.billing!.lastName?.isNotEmpty ?? false)
        //         ? user!.billing!.lastName
        //         : user!.lastName,
        //     email: (user!.billing!.email?.isNotEmpty ?? false)
        //         ? user!.billing!.email
        //         : user!.email,
        //     street: user!.billing!.address1,
        //     country: user!.billing!.country,
        //     state: user!.billing!.state,
        //     phoneNumber: user!.billing!.phone,
        //     city: user!.billing!.city,
        //     zipCode: user!.billing!.postCode);
        // Provider.of<CartModel>(context, listen: false).setAddress(add);
        // Navigator.of(context).pop();
        // widget.callback(add);
      },
      child: Container(
        decoration: BoxDecoration(
            color: Theme.of(context).primaryColorLight,
            borderRadius: BorderRadius.circular(10)),
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.all(15),
        margin: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              S.of(context).billingAddress,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            const SizedBox(height: 10),
            Text(userFullName),
            Text(user!.billing!.phone ?? ''),
            Text(user!.billing!.email ?? ''),
            Text(user!.billing!.address1 ?? ''),
            Text(user!.billing!.city ?? ''),
            Text(user!.billing!.postCode ?? '')
          ],
        ),
      ),
    );
  }

  Widget _renderShippingAddress() {
    if (user == null || user!.shipping == null) return const SizedBox();
    final userFullName =
        '${user!.billing!.firstName ?? ''} ${user!.billing!.lastName ?? ''}'
            .trim();
    return GestureDetector(
      onTap: () {
        // final add = Address(
        //   firstName: (user!.shipping!.firstName?.isNotEmpty ?? false)
        //       ? user!.shipping!.firstName
        //       : user!.firstName,
        //   lastName: (user!.shipping!.lastName?.isNotEmpty ?? false)
        //       ? user!.shipping!.lastName
        //       : user!.lastName,
        //   email: user!.email,
        //   street: user!.shipping!.address1,
        //   country: user!.shipping!.country,
        //   state: user!.shipping!.state,
        //   city: user!.shipping!.city,
        //   zipCode: user!.shipping!.postCode,
        //   phoneNumber: user!.shipping!.phone,
        // );
        // Provider.of<CartModel>(context, listen: false).setAddress(add);
        // Navigator.of(context).pop();
        // widget.callback(add);
      },
      child: Container(
        decoration: BoxDecoration(
            color: Theme.of(context).primaryColorLight,
            borderRadius: BorderRadius.circular(10)),
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.all(15),
        margin: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              S.of(context).shippingAddress,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            const SizedBox(height: 10),
            Text(userFullName),
            Text(user!.shipping!.address1 ?? ''),
            Text(user!.shipping!.city ?? ''),
            Text(user!.shipping!.postCode ?? '')
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // _renderBillingAddress(),
          // _renderShippingAddress(),
          Column(
            children: [
              if (listAddress.isEmpty && !isLoading)
                Center(
                  child: Image.asset(
                    kEmptySearch,
                    width: 120,
                    height: 120,
                  ),
                ),
              if (listAddress.isEmpty && isLoading)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: kLoadingWidget(context),
                ),
              ...List.generate(listAddress.length, (index) {
                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(
                      color: select[index]
                          ? Theme.of(context).primaryColor
                          : Theme.of(context).primaryColorLight,
                      width: 3
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          select = List.filled(1000, false);
                          selectedAddress = listAddress[index];
                          select[index] = !select[index];
                        });
                        Provider.of<CartModel>(context, listen: false)
                            .setAddress(listAddress[index]);
                      },
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                            color: Theme.of(context).primaryColorLight),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child:
                                    convertToCard(context, listAddress[index]!),
                              ),
                              GestureDetector(
                                onTap: () {
                                  removeData(index);
                                },
                                child: Icon(
                                  Icons.delete,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                              const SizedBox(width: 10),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              })
            ],
          ),
          const SizedBox(height: 10),
          if (kPaymentConfig['allowSearchingAddress'])
            if (kGoogleAPIKey.isNotEmpty)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    child: ButtonTheme(
                      height: 60,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          elevation: 0.0,
                          onPrimary: Theme.of(context).colorScheme.secondary,
                          primary: Theme.of(context).primaryColorLight,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ChooseAddressScreen(updateState),
                            ),
                          ).then((value) => afterFirstLayout(context));
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: Text(
                            S.of(context).addAddress.toUpperCase(),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // ButtonTheme(
                  //   height: 60,
                  //   child: ElevatedButton(
                  //     style: ElevatedButton.styleFrom(
                  //       elevation: 0.0,
                  //       onPrimary: Theme.of(context).colorScheme.secondary,
                  //       primary: Theme.of(context).primaryColorLight,
                  //     ),
                  //     onPressed: () async {
                  //       final LocationResult? result =
                  //           await Navigator.of(context).push(
                  //         MaterialPageRoute(
                  //           builder: (context) => PlacePicker(
                  //             kIsWeb
                  //                 ? kGoogleAPIKey['web']
                  //                 : isIos
                  //                     ? kGoogleAPIKey['ios']
                  //                     : kGoogleAPIKey['android'],
                  //           ),
                  //         ),
                  //       ) as LocationResult;
                  //
                  //       if (result != null) {
                  //         address!.country = result.country;
                  //         address!.street = result.street;
                  //         address!.state = result.state;
                  //         address!.city = result.city;
                  //         address!.zipCode = result.zip;
                  //         if (result.latLng?.latitude != null &&
                  //             result.latLng?.latitude != null) {
                  //           address!.mapUrl =
                  //               'https://maps.google.com/maps?q=${result.latLng?.latitude},${result.latLng?.longitude}&output=embed';
                  //           address!.latitude =
                  //               result.latLng?.latitude.toString();
                  //           address!.longitude =
                  //               result.latLng?.longitude.toString();
                  //         }
                  //
                  //         setState(() {
                  //           _cityController.text = address!.city ?? '';
                  //           _stateController.text = address!.state ?? '';
                  //           _streetController.text = address!.street ?? '';
                  //           _zipController.text = address!.city ?? '';
                  //           _countryController.text = address!.country ?? '';
                  //         });
                  //         final c =
                  //             Country(id: result.country, name: result.country);
                  //         states = await Services().widget.loadStates(c);
                  //         setState(() {});
                  //       }
                  //     },
                  //     child: Row(
                  //       mainAxisAlignment: MainAxisAlignment.center,
                  //       children: <Widget>[
                  //         const Icon(
                  //           CupertinoIcons.arrow_up_right_diamond,
                  //           size: 18,
                  //         ),
                  //         const SizedBox(width: 10.0),
                  //         Text(S.of(context).searchingAddress.toUpperCase()),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                ],
              ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: ButtonTheme(
                  height: 45,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      onPrimary: Colors.white,
                      primary: Theme.of(context).primaryColor,
                    ),
                    onPressed: _onNext,
                    child: Text((kPaymentConfig['EnableShipping']
                        ? S.of(context).continueToShipping
                        : (kPaymentConfig['EnableReview'] ?? true)
                        ? S.of(context).continueToReview
                        : S.of(context).continueToPayment)
                        .toUpperCase(),),
                  ),
                ),
              ),
              // ElevatedButton(
              //   style: ElevatedButton.styleFrom(
              //     elevation: 0.0,
              //     onPrimary: Colors.white,
              //     primary: Theme.of(context).primaryColor,
              //   ),
              //   onPressed: _onNext,
              //   child: Padding(
              //     padding: const EdgeInsets.symmetric(horizontal: 30.0),
              //     child: Text(
              //         (kPaymentConfig['EnableShipping']
              //                 ? S.of(context).continueToShipping
              //                 : (kPaymentConfig['EnableReview'] ?? true)
              //                     ? S.of(context).continueToReview
              //                     : S.of(context).continueToPayment)
              //             .toUpperCase(),
              //         style: const TextStyle(fontSize: 12)),
              //   ),
              // )
            ],
          ),
          const SizedBox(height: 50),
        ],
      ),
    );
  }

  /// Load Shipping beforehand
  void _loadShipping({bool beforehand = true}) {
    Services().widget.loadShippingMethods(
        context, Provider.of<CartModel>(context, listen: false), beforehand);
  }

  /// on tap to Next Button
  void _onNext() {
    {
      if (selectedAddress != null) {
        Provider.of<CartModel>(context, listen: false).setAddress(address);
        _loadShipping(beforehand: false);
        widget.onNext!();
      } else {
        _snackBar(S.of(context).pleaseSelectAddress);
      }
    }
  }

  void _snackBar(String text) {
    if (mounted) {
      final snackBar = SnackBar(
        content: Text(text),
        duration: const Duration(seconds: 10),
        action: SnackBarAction(
          label: S.of(context).close,
          onPressed: () {
            // Some code to undo the change.
          },
        ),
      );
      // ignore: deprecated_member_use
      widget.scaffoldKey.currentState!.showSnackBar(snackBar);
    }
  }

  Widget renderStateInput() {
    if (states.isNotEmpty) {
      var items = <DropdownMenuItem>[];
      for (var item in states) {
        items.add(
          DropdownMenuItem(
            value: item.id,
            child: Text(item.name),
          ),
        );
      }
      String? value;

      Object? firstState = states.firstWhereOrNull(
          (o) => o.id.toString() == address!.state.toString());

      if (firstState != null) {
        value = address!.state;
      }

      return DropdownButton(
        items: items,
        value: value,
        onChanged: (dynamic val) {
          setState(() {
            address!.state = val;
          });
        },
        isExpanded: true,
        itemHeight: 70,
        hint: Text(S.of(context).stateProvince),
      );
    } else {
      return TextFormField(
        controller: _stateController,
        autofillHints: const [AutofillHints.addressState],
        validator: (val) {
          return val!.isEmpty ? S.of(context).streetIsRequired : null;
        },
        decoration: InputDecoration(labelText: S.of(context).stateProvince),
        onSaved: (String? value) {
          address!.state = value;
        },
      );
    }
  }
}
