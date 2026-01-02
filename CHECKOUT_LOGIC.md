# Checkout Screen Logic Implementation

## Overview
The checkout screen has been redesigned to match Shopper's layout with the following features:
- Shop-separated items with expandable sections
- 3 types of vouchers per shop (Shop, Platform, FreeShip)
- Address selection with modal
- Clear price breakdown
- Payment method selection (COD, VNPay, Momo)

## Key Components

### 1. ShopVoucherSelection Class
```dart
class ShopVoucherSelection {
  int? shopCouponId;      // Shop-specific voucher
  int? platformCouponId;  // Platform-wide discount
  int? freeshipCouponId;  // Free shipping voucher
}
```

### 2. State Management
- `_selectedVouchers`: Map<int, ShopVoucherSelection> - tracks selected coupons per shop
- `_expandedShops`: Map<int, bool> - tracks which shops are expanded
- `_selectedPaymentMethod`: String - COD, VNPay, or Momo
- `_selectedAddress`: String - currently selected delivery address
- Coupon caches: `_shopCouponsCache`, `_platformCouponsCache`, `_freeshipCouponsCache`

### 3. Main Sections

#### Address Selection
- Clicking the address area shows a modal bottom sheet
- Users can select from available addresses
- Currently implements default address (can be extended)

#### Shop Sections (Expandable)
Each shop has:
- Header with shop name (clickable to expand/collapse)
- Product items with images, variants, prices, quantities
- 3 voucher selection rows (Shop, Platform, FreeShip)
- Shop subtotal

#### Price Summary
- Product subtotal
- Shipping fees
- Voucher discounts
- **Final total**

#### Payment Methods
- Radio button selection for:
  - COD (Cash on Delivery)
  - VNPay
  - Momo

### 4. Voucher Selection Logic

#### _showVoucherModal()
- Opens a bottom sheet for each voucher type
- Displays available coupons with:
  - Discount code and amount
  - Minimum order requirement
- Allows selecting "No voucher" option
- Updates `_selectedVouchers` state

#### Discount Calculation (Implemented)
Based on the provided JavaScript logic:
```
1. Shop Voucher (SHOP):
   - Applied to subtotal
   - Must meet minOrderAmount
   - Can be % or fixed amount
   
2. Platform Voucher (PLATFORM):
   - Applied to (subtotal - shopDiscount)
   - Must meet minOrderAmount
   - Can be % or fixed amount
   - Can only use 1 per platform (disabled if already used elsewhere)
   
3. Freeship Voucher (FREESHIP):
   - Applied to shipping fee
   - Can be % of shipping or fixed amount
```

### 5. Order Collection

When placing an order, `collectOrderData()` (conceptually):
```dart
{
  cartItemIds: [cartItemId1, cartItemId2, ...],
  shopCoupons: [
    {
      shopId: 1,
      shopCouponId: 101,
      platformCouponId: 201,
      freeshipCouponId: 301,
    },
    // ... for each shop
  ],
  methodPayment: 'COD' | 'VNPay' | 'Momo',
  idAddress: 'address_id',
  token: 'checkout_token'
}
```

### 6. API Integration

#### Coupon Loading
- `CouponService.getCouponShop(shopId)` - Load shop vouchers
- `CouponService.getCouponPlatForm()` - Load platform vouchers
- Cache results in `_loadCoupons()`

#### Order Placement
- `CheckoutService.placeOrder(orderData)` - Submit order
- For COD: Show success dialog
- For VNPay/Momo: Continue to payment URL

## Future Enhancements

1. **Address Selection Screen**
   - Full address management
   - Add new addresses
   - Edit existing addresses
   - Distance-based shipping calculation

2. **Discount Calculation**
   - Real-time discount preview
   - Shipping fee calculation per shop
   - Coupon validity validation
   - Conflict detection for multiple coupons

3. **Payment Integration**
   - Open VNPay/Momo URLs in WebView or browser
   - Payment status tracking
   - Retry payment functionality

4. **Order Confirmation**
   - Show detailed order summary
   - Order tracking information
   - Estimated delivery date

## Notes
- Currently uses demo address selection
- Shipping fees are hardcoded as 0
- Freeship coupon service needs to be added to CouponService
- Discount calculations follow JavaScript logic from original Shopper implementation
