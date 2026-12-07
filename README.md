
# Mini Shop

A Flutter Mini Shop application developed as part of a Flutter API and State Management assignment.

## Project Description

Mini Shop is a shopping application that retrieves product data from the DummyJSON REST API. Users can browse products, search for products, manage their shopping cart, and save favorite products.

## Features

- Fetch products using REST API (GET)
- Display products in List View and Grid View
- Search products using Search API
- Add products to shopping cart
- Increase and decrease product quantities
- Remove products using Dismissible
- Add and remove favorite products
- Manage application state using Provider
- Checkout using POST API
- Display Loading and Error states

## Technologies

- Flutter
- Dart
- REST API
- HTTP Package
- Provider
- DummyJSON API

## API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | /products | Retrieve products |
| GET | /products/search?q=... | Search products |
| POST | /carts/add | Add cart data |

Base URL: https://dummyjson.com

## Project Structure

```text
lib/
├── models/
├── providers/
├── screens/
├── services/
├── widgets/
└── main.dart
```

## Installation

1. Clone this repository.
2. Open the project folder.
3. Install dependencies:

   flutter pub get

4. Run the application:

   flutter run -d chrome

## Developer

Thatchapan Homthong

Computer Engineering
