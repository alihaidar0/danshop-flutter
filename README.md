# 🛍️ Danshop — Flutter E-Commerce App

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-2.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-2.15+-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Provider](https://img.shields.io/badge/Provider-6.0-764ABC?style=for-the-badge)
![Firebase](https://img.shields.io/badge/Firebase-9.x-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)

**A full-featured Flutter e-commerce mobile application with multi-platform support, real-time Firebase integration, and Provider-based state management.**

[Features](#-features) • [Architecture](#-architecture) • [Getting Started](#-getting-started) • [Structure](#-project-structure) • [Navigation](#-navigation-flow) • [Payments](#-payment--data-flow) • [Contributing](#-contributing)

</div>

---

## ✨ Features

| Category | Capabilities |
|---|---|
| 🔐 **Authentication** | Email/Password, Google, Apple, Facebook, SMS OTP |
| 🛒 **Shopping** | Product listing, filters, categories, wishlist, cart |
| 💳 **Payments** | Stripe, PayPal, Razorpay, PayTM, WalletPay |
| 📦 **Orders** | Order history, tracking, re-order, delivery status |
| 🌍 **Localization** | 35+ languages, RTL support, dynamic config per locale |
| 🔔 **Notifications** | Firebase Push, OneSignal, local notifications |
| 🏪 **Multi-Vendor** | Vendor onboarding, store management, vendor chat |
| 🎨 **UI** | Dark/Light theme, dynamic layouts, Rive animations |
| 📡 **Backends** | WooCommerce, Magento, OpenCart, Shopify, Strapi |

---

## 🏗️ Architecture

The app follows a **layered, provider-driven architecture** separating concerns cleanly across presentation, business logic, and data layers.

```mermaid
graph TD
    subgraph Presentation["🖼️ Presentation Layer"]
        Screens["Screens\n(screens/)"]
        Widgets["Widgets\n(widgets/)"]
        Modules["Feature Modules\n(modules/)"]
    end

    subgraph State["⚙️ State Management — Provider"]
        AppModel["AppModel"]
        CartModel["CartModel"]
        UserModel["UserModel"]
        ProductModel["ProductModel"]
        OrderModel["OrderModel"]
        NotifModel["NotificationModel"]
    end

    subgraph Services["🔌 Services Layer"]
        BaseServices["BaseServices\n(Abstract)"]
        WooService["WooCommerce\nService"]
        MagentoService["Magento\nService"]
        OpenCartService["OpenCart\nService"]
        FirebaseService["Firebase\nService"]
        WalletService["Wallet\nService"]
    end

    subgraph Data["💾 Data / Config"]
        LocalStorage["LocalStorage"]
        FireStore["Cloud Firestore"]
        RemoteConfig["Firebase\nRemote Config"]
        ConfigJSON["Config JSON\n(per locale)"]
    end

    subgraph External["🌐 External APIs"]
        WooAPI["WooCommerce\nREST API"]
        MagentoAPI["Magento API"]
        FirebaseAPI["Firebase SDK"]
        PaymentAPIs["Payment\nGateways"]
    end

    Screens --> State
    Widgets --> State
    Modules --> State
    State --> Services
    Services --> Data
    Services --> External
    FirebaseService --> FirebaseAPI
    WooService --> WooAPI
    MagentoService --> MagentoAPI
```

---

## 🗂️ Project Structure

```mermaid
graph LR
    Root["📁 danshop/"]

    Root --> Lib["📁 lib/"]
    Root --> Assets["📁 assets/"]
    Root --> Config["📁 lib/config/"]
    Root --> Android["📁 android/"]
    Root --> IOS["📁 ios/"]

    Lib --> Common["📁 common/\n config · constants\n theme · tools"]
    Lib --> Models["📁 models/\n entities · cart\n order · user"]
    Lib --> Screens["📁 screens/\n home · cart · checkout\n products · search · orders\n users · settings · blog"]
    Lib --> Widgets["📁 widgets/\n product · blog · common\n backdrop · scanner"]
    Lib --> Modules["📁 modules/\n firebase · audio · ads\n wallet · sms_login\n dynamic_layout"]
    Lib --> Services["📁 services/\n base · wordpress\n notification · wallet"]
    Lib --> Frameworks["📁 frameworks/\n woocommerce · magento\n opencart · wordpress"]
    Lib --> Generated["📁 generated/\n intl · i18n · l10n"]
    Lib --> Routes["📁 routes/\n route.dart\n flux_navigate.dart"]

    Config --> ConfigFiles["config_en.json\nconfig_ar.json\nconfig_ru.json\n... (25+ locales)"]
    Config --> Mocks["📁 mocks/\n product · category\n blog · filter"]
```

---

## 🧭 Navigation Flow

```mermaid
flowchart TD
    Launch(["🚀 App Launch"])
    Splash["Splash Screen\n(Rive / Flare animation)"]
    Onboard["Onboarding\n(first launch only)"]
    Auth{"Authenticated?"}
    
    Login["Login Screen\nEmail / Google / Apple /\nFacebook / SMS OTP"]
    Register["Registration\nwith Gender Field"]
    ForgotPW["Forgot Password"]
    
    MainTab["🏠 Main Tab Navigation"]
    
    Home["Home Screen\nDynamic Layout"]
    Categories["Categories\nIcon / Grid / Side Menu"]
    Search["Search Screen\nFilters + Recent"]
    Cart["Cart Screen\nCoupon · Wishlist · Points"]
    Profile["Profile / Settings\nLanguage · Currency · Notif"]

    ProductList["Product Listing\nGrid / List / Staggered"]
    ProductDetail["Product Detail\nVariants · Reviews · Gallery"]
    AddToCart["Add to Cart\n+ Quantity Selection"]
    
    Checkout["Checkout\nAddress · Shipping · Payment"]
    PaymentMethod["Payment Method\nStripe / PayPal / Razorpay\nWallet / COD"]
    OrderSuccess["✅ Order Success"]
    OrderHistory["Order History\n+ Tracking"]

    Launch --> Splash --> Onboard --> Auth
    Auth -- No --> Login
    Login --> Register
    Login --> ForgotPW
    Auth -- Yes --> MainTab
    Login -- Success --> MainTab

    MainTab --> Home
    MainTab --> Categories
    MainTab --> Search
    MainTab --> Cart
    MainTab --> Profile

    Home --> ProductList
    Categories --> ProductList
    Search --> ProductList
    ProductList --> ProductDetail
    ProductDetail --> AddToCart --> Cart

    Cart --> Checkout --> PaymentMethod --> OrderSuccess
    OrderSuccess --> OrderHistory
```

---

## 💳 Payment & Data Flow

```mermaid
sequenceDiagram
    actor User
    participant App as Flutter App
    participant Provider as Provider State
    participant Service as Backend Service
    participant Gateway as Payment Gateway
    participant Firebase as Firebase

    User->>App: Add item to cart
    App->>Provider: CartModel.addItem()
    Provider->>Provider: Update cart state
    Provider-->>App: notifyListeners()
    App-->>User: Cart updated (UI refresh)

    User->>App: Proceed to checkout
    App->>Provider: CartModel.checkout()
    App->>Service: fetchShippingMethods()
    Service-->>App: Shipping options

    User->>App: Select payment method
    App->>Gateway: Initialize payment (Stripe/PayPal/Razorpay)
    Gateway-->>User: Payment UI / WebView
    User->>Gateway: Confirm payment
    Gateway-->>App: Payment success callback

    App->>Service: createOrder(cartData, paymentRef)
    Service-->>App: Order confirmation + ID

    App->>Firebase: Log purchase event (Analytics)
    App->>Firebase: Send push notification (trigger)
    Firebase-->>User: 🔔 "Order confirmed" push

    App->>Provider: CartModel.clearCart()
    App-->>User: ✅ Order success screen
```

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK `>=2.15.0 <3.0.0`
- Dart SDK `>=2.15.0`
- Android Studio / VS Code
- Firebase project configured
- A WooCommerce / Magento / OpenCart backend (or use mock data)

### Installation

```bash
# 1. Clone the repository
git clone git@github.com:[GITHUB_USERNAME]/danshop.git
cd danshop

# 2. Install dependencies
flutter pub get

# 3. Configure your backend
# Edit lib/env.dart and set your store URL, keys, etc.

# 4. Set up Firebase
# Replace android/app/google-services.json
# Replace ios/GoogleService-Info.plist

# 5. Run the app
flutter run
```

### Configuration

The app is driven by locale-specific JSON configs in `lib/config/`:

```bash
lib/config/
├── config_en.json   # English (default)
├── config_ar.json   # Arabic (RTL)
├── config_ru.json   # Russian
└── ...              # 25+ locales
```

Key fields in each config:
- `serverConfig` — backend URL + API keys
- `layoutConfig` — dynamic home layout blocks
- `paymentConfig` — enabled payment methods
- `themeConfig` — colors, fonts, dark mode

---

## 🔌 Backend Support

| Backend | Service File | Notes |
|---|---|---|
| WooCommerce | `frameworks/woocommerce/` | Full support, variants, coupons |
| Magento | `frameworks/magento/` | REST API v1 |
| OpenCart | `frameworks/opencart/` | mstore extension required |
| WordPress | `frameworks/wordpress/` | Blog/posts only |
| Shopify | `models/cart/cart_model_shopify.dart` | Cart + checkout |
| Strapi | `models/cart/cart_model_strapi.dart` | Headless CMS |

---

## 🌍 Localization

The app supports **35+ languages** via Flutter's `intl` package with auto-generated ARB files.

```bash
# Regenerate localization files after editing .arb files
flutter pub run intl_utils:generate
```

Supported locales include: `ar, bn, bs, cs, de, el, en, es, fa, fi, fr, he, hi, hu, id, it, ja, km, kn, ko, ku, lo, mr, ms, nl, pl, pt, ro, ru, sk, sr, sv, sw, ta, th, tr, uk, uz, vi, zh`

---

## 📦 Key Dependencies

| Package | Version | Purpose |
|---|---|---|
| `provider` | 6.0.2 | State management |
| `firebase_core` | 1.11.0 | Firebase base |
| `cloud_firestore` | 3.1.6 | Real-time database |
| `firebase_auth` | 3.3.5 | Authentication |
| `firebase_messaging` | 11.2.5 | Push notifications |
| `webview_flutter` | 3.0.0 | In-app browser |
| `google_maps_flutter` | 2.1.1 | Maps integration |
| `rive` | 0.8.1 | Animated splash |
| `onesignal_flutter` | 3.2.7 | OneSignal push |
| `razorpay_flutter` | git | Razorpay payments |

---

<div align="center">
Built with ❤️ using Flutter & Provider
</div>