# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-01-22

### Added
- Initial release of FIB Payments Flutter plugin
- Payment creation with customizable amounts and descriptions
- Payment status checking functionality
- Payment cancellation support
- Payment refund processing
- Deep link integration for payment completion redirects
- Multi-environment support (dev, stage, prod)
- Cross-platform support for Android and iOS
- Comprehensive error handling with custom exceptions
- Example app demonstrating all features
- Complete API documentation

### Features
- `FibPayments` main class for payment operations
- `PaymentRequest` model for payment creation
- `PaymentResponse` model with app links and QR codes
- `PaymentStatus` model for status information
- `FibAuthException` and `FibApiException` for error handling
- Deep link handling for seamless payment completion
- Support for FIB Personal, Business, and Corporate app links

### Documentation
- Comprehensive README with usage examples
- API reference documentation
- Setup instructions for Android and iOS
- Error handling examples
- Deep link integration guide