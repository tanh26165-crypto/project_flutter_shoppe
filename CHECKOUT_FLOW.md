# Checkout Flow Documentation

## Overview
Complete checkout implementation with cart validation, address selection, coupon management, and order placement.

## Data Structure: CheckoutData Response

Backend returns from `POST /checkout` endpoint:

```json
{
  "checkoutToken": "0cf8d212-0b61-4fb1-964b-2e3661865e1b",
  "addresses": [
    {
      "id": "e038a89a-544a-4f59-bf21-0045a80d878f",
      "street": "jasvfsvk",
      "wardCode": "22306",
      "wardName": "Xã Phước Kiển",
      "districtId": "1534",
      "districtName": "Huyện Nhà Bè",
      "provinceId": "202",
      "provinceName": "Hồ Chí Minh",
      "phone": "0835700145",
      "default": true,
      "isDefault": true
    }
  ],
  "shippingFees": {
    "16": 29001.0  // Per shop shipping fee
  },
  "groupedCart": {
    "16": [  // Shop ID
      {
        "cartItemId": 146,
        "cartId": 5,
        "quantity": 2,
        "variantId": 9,
        "productId": 12,
        "productName": "authun dep 2025",
        "variantName": "Mau sắc: Xanh / Size: L",
        "imageVariant": "a1dd3e0a-4547-461c-a2cd-323e13981560_...",
        "price": 300000.0,
        "shopId": 16,
        "shopName": "shop 1",
        "flashSalePrice": 255000.0,
        "discountPercent": 15,
        "availableQty": 10,
        "sku": "AOTHUNXMA1"
      }
    ]
  },
  "shopCoupons": {
    "16": []  // Shop coupons per shop
  },
  "platformCoupons": [],  // Global platform coupons
  "freeshipCoupons": [],  // Free shipping coupons
  "selectedShopCoupons": {},
  "selectedPlatformCoupons": {},
  "selectedFreeshipCoupons": {},
  "user": { /* user details */ },
  "success": true
}
```

## Two-Step Checkout Flow

### Step 1: Cart Validation (cart_screen.dart)
```dart
// Prepare validation data
final checkoutValidationData = CheckCartItem(
  cartItemIds: selectedCartItems.map((item) => item.cartItemId).toList(),
  shopCoupons: selectedCoupons,
  methodPayment: paymentMethod,
  idAddress: selectedAddressId,
  token: '', // Initially empty
);

// Call checkoutCart to validate
final validateResult = await checkoutService.checkoutCart(uid, checkoutValidationData);
```

**Backend Endpoint:** `POST /cart/checkout/{userId}`
- Validates stock availability
- Validates addresses
- Returns basic validation result

### Step 2: Get Complete Checkout Data (cart_screen.dart)
```dart
// Same validation data used as query
final checkoutDataResult = await checkoutService.getCheckoutData(checkoutValidationData);

// Merge results
final mergedCheckoutData = {
  ...checkoutDataResult,
  'checkoutToken': checkoutDataResult['checkoutToken'] ?? checkoutDataResult['token'] ?? '',
};

// Navigate to checkout screen
navigator.push(CheckoutScreen(
  items: selectedItems,
  checkoutData: mergedCheckoutData,
  userId: userId,
));
```

**Backend Endpoint:** `POST /checkout` 
- Accepts `CheckCartItem` as JSON body
- Returns complete checkout context:
  - User info
  - All available addresses
  - All available coupons (shop, platform, freeship)
  - Grouped cart items by shop
  - Shipping fees per shop
  - Checkout token for later validation

## CheckoutScreen Implementation

### Key Features:

#### 1. Address Selection
```dart
// Get list of addresses from checkoutData
final addresses = checkoutData['addresses'] as List;

// User can select any address
// Default address has `default: true` or `isDefault: true`
// Selected address stored in `_selectedAddress` Map<String, dynamic>

// Extract ID for order submission
final addressId = _getSelectedAddress()['id'];
```

#### 2. Coupon Management (3 Types Per Shop)
```dart
// Data structure for tracking selections per shop
class ShopVoucherSelection {
  int? shopCouponId;       // Shop-specific coupon
  int? platformCouponId;   // Platform-wide coupon
  int? freeshipCouponId;   // Free shipping coupon
}

// Storage
Map<int, ShopVoucherSelection> _selectedVouchers = {};

// Load coupons from checkoutData
_loadCouponsFromData() {
  for (var shopId in groupedCart.keys) {
    _shopCouponsCache[shopId] = checkoutData['shopCoupons'][shopId];
    _platformCouponsCache[shopId] = checkoutData['platformCoupons'];
    _freeshipCouponsCache[shopId] = checkoutData['freeshipCoupons'];
  }
}

// Apply coupons and calculate discounts
double _calculateCouponDiscount(Coupon coupon, double subtotal) {
  // Check minimum order amount
  if (subtotal < coupon.minOrderAmount) return 0;
  
  // Apply discount based on type
  if (coupon.discountType == 'PERCENT') {
    double discount = subtotal * coupon.discountValue / 100;
    // Cap at maximum discount
    if (coupon.maxDiscount != null) {
      discount = min(discount, coupon.maxDiscount);
    }
    return discount;
  } else {
    return coupon.discountValue;
  }
}
```

#### 3. Discount Calculation (Multi-Step Per Shop)
```dart
// For each shop: Apply discounts in order
// 1. Shop coupon discount (on original subtotal)
double shopDiscount = _calculateCouponDiscount(shopCoupon, subtotal);

// 2. Platform coupon discount (on amount after shop discount)
double platformDiscount = _calculateCouponDiscount(
  platformCoupon, 
  subtotal - shopDiscount
);

// 3. Freeship coupon discount (typically on shipping fee)
double shippingFee = _getShippingFee(shopId);
double freeshipDiscount = _calculateCouponDiscount(
  freeshipCoupon,
  shippingFee
);
```

#### 4. Shipping Fees
```dart
// Per-shop shipping fee from checkoutData
double _getShippingFee(int shopId) {
  final shippingFees = checkoutData['shippingFees'] as Map;
  return (shippingFees[shopId.toString()] as num?)?.toDouble() ?? 30000.0;
}

// Total shipping = sum of all shop fees
double _calculateTotalShippingFee() {
  double total = 0;
  for (var shopId in groupedByShop.keys) {
    total += _getShippingFee(shopId);
  }
  return total;
}
```

#### 5. Price Summary
```
Tổng tiền hàng:      {total}
Phí vận chuyển:      +{totalShippingFee}
Giảm Voucher Shop:   -{shopDiscount}
Giảm Voucher Sàn:    -{platformDiscount}
Giảm Vận chuyển:     -{freeshipDiscount}
─────────────────────────────
Thành tiền:          {grandTotal}

Where: grandTotal = total + totalShippingFee - allDiscounts
```

### UI Structure
```
├── Delivery Address Section
│   └── Address selector modal (with all addresses from checkoutData)
├── Shop Sections (Collapsible)
│   ├── Shop Header + Expand/Collapse
│   ├── Cart Items (with flash sale prices)
│   ├── Discount Summary
│   └── Voucher Selection (3 rows for 3 coupon types)
├── Price Summary
│   ├── Product subtotal
│   ├── Shipping fees
│   ├── Individual discount rows
│   └── Grand total (red)
├── Payment Method Selection
│   ├── COD (Cash on Delivery)
│   ├── VNPay
│   └── Momo
└── Place Order Button
```

## Order Submission (Step 3)

```dart
// Build CheckCartItem with all selections
final orderData = CheckCartItem(
  cartItemIds: [146, 145],  // From cart items
  shopCoupons: [
    ShopCouponDto(
      shopId: 16,
      shopCouponId: 1,      // Selected or null
      platformCouponId: null,
      freeshipCouponId: null,
    )
  ],
  methodPayment: 'COD',  // Selected payment method
  idAddress: 'e038a89a-544a-4f59-bf21-0045a80d878f',  // Selected address ID
  token: 'checkoutToken',  // From checkoutData
);

// Submit order
await checkoutService.placeOrder(orderData);
```

**Backend Endpoint:** `POST /checkout/placeOrder`
- Expects CheckCartItem in request body
- Validates token, address, coupons
- Deducts inventory
- Creates order

## Key Methods in CheckoutScreen

| Method | Purpose |
|--------|---------|
| `_loadCouponsFromData()` | Load coupons from checkoutData on init |
| `_groupItemsByShop()` | Group cart items by shop ID |
| `_calculateShopSubtotal()` | Sum prices for a shop's items |
| `_calculateCouponDiscount()` | Apply coupon logic (min order, percent/amount, max cap) |
| `_calculateShopDiscounts()` | Calculate 3 discount types for one shop |
| `_calculateTotalDiscounts()` | Aggregate discounts across all shops |
| `_getShippingFee()` | Get fee for specific shop |
| `_calculateTotalShippingFee()` | Sum all shipping fees |
| `_getSelectedAddress()` | Return selected address or default |
| `_buildAddressText()` | Format address for display |
| `_showAddressSelection()` | Modal to select from available addresses |
| `_showVoucherModal()` | Modal to select coupon for a shop |
| `_placeOrder()` | Build CheckCartItem and submit order |

## Error Handling

- Network errors show specific messages (CORS hints, URL info)
- Missing token → Use from checkoutData['checkoutToken']
- Missing address → Use first address or default
- Missing coupon → Omit or set to null in ShopCouponDto
- Invalid coupon → Skip discount calculation

## Frontend Status: ✅ COMPLETE

All Dart files compile without errors:
- ✅ cart_screen.dart - 2-step checkout flow
- ✅ checkout_screen.dart - Complete UI and logic
- ✅ checkout_service.dart - All API methods
- ✅ check_cart_item.dart - Data models

## Backend Integration Checklist

Backend needs:
- ✅ POST /cart/checkout/{userId} endpoint
- ✅ POST /checkout endpoint (supporting @RequestBody)
- ✅ POST /checkout/placeOrder endpoint
- ✅ Return checkoutToken in response
- ✅ Return addresses from user profile
- ✅ Return groupedCart by shop
- ✅ Return shippingFees per shop
- ✅ Return available coupons (shop, platform, freeship)

## Next Steps

1. **Test checkout flow end-to-end** once backend endpoints are fully implemented
2. **Implement payment URL handling** for VNPay/Momo (webview)
3. **Add address CRUD operations** (currently only selecting from existing)
4. **Implement freeship coupon service** if not already available
5. **Add order history screen** to show past orders
6. **Add order tracking** feature
