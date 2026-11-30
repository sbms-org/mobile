# Changelog

## v2.0.1 - 2026-06-25

### Added
- **Manual payment methods** — sellers can configure Bank Transfer, Chapa, Telebirr, and CBE Birr; customers pay externally and upload a receipt
- **Payment verification** — service providers review uploaded receipts and approve or reject them from the booking detail page
- **Seller payment settings** — manage your service provider's payment methods and set a default from Settings
- **Payment tracking** — booking timeline now shows receipt upload and verification steps so customers always know where their payment stands

### Changed
- All payments are now receipt-based — no automated gateway integrations, giving sellers full control over verification

### Fixed
- Various crash fixes and stability improvements

## v1.9.8 - 2026-06-20

### 🚀 New
- **Quarterly subscription plan** — a brand new 90-day plan at 1,350 ETB, offering better value than monthly with more featured slots and advanced analytics
- **Pricing plans on the landing page** — visitors can now see all three subscription options (Monthly, Quarterly, Yearly) right on the homepage
- **Admins can manage plans** — subscription pricing, durations, and features are now configurable from the admin settings page

### ✨ Improved
- **Smarter plan display** — quarterly plans are highlighted as "Most Popular" and yearly plans as "Best Value" when subscribing
- **Progress bars now accurate** — your subscription progress bar shows the right timeline for your specific plan (30, 90, or 365 days)
- **Cleaner landing page** — removed the Admin Center card from "Ways to Use ServiceBook" since it's for internal use only

### 🔧 Fixed
- Subscription end dates now calculate correctly for all plan types
- Minor bug fixes and stability improvements

## v1.9.6 - 2026-05-28

### Fixed
- Map rendering performance improvements
- Push notification delivery on low-battery mode
- Arabic localization text overflow

## v1.9.5 - 2026-05-20

### Added
- Multi-language support (English / Amharic)
- Dark mode toggle
- Service Provider verification badge display

### Changed
- Improved loading states and skeleton screens

## v1.9.4 - 2026-05-10

### Added
- Emergency service provider locator
- Share service provider details via external apps

### Fixed
- Session expiration handling

## v1.9.0 - 2026-04-15

### Added
- User authentication with phone number
- Service Provider search and filter system
- Real-time chat with service providers
- Favorites and recent searches
- Push notifications for messages and updates

### Changed
- Complete UI redesign with new color scheme
- Migrated to Riverpod state management
