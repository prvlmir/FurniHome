# FurniHome

**A modern furniture e-commerce platform built with Ruby on Rails.**

Discover furniture, explore collections, manage your shopping cart and place orders through a clean, responsive storefront. FurniHome also includes an administration dashboard for managing products, inventory, orders and customer messages.

![Ruby](https://img.shields.io/badge/Ruby-3.4.13-CC342D?style=flat-square&logo=ruby&logoColor=white)
![Rails](https://img.shields.io/badge/Rails-8.1.4.1-D30001?style=flat-square&logo=rubyonrails&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-Database-003B57?style=flat-square&logo=sqlite&logoColor=white)
![Stimulus](https://img.shields.io/badge/Stimulus-JavaScript-77E8B9?style=flat-square&logo=stimulus&logoColor=black)
![Minitest](https://img.shields.io/badge/Minitest-27%20tests%20passed-2E7D32?style=flat-square)

![FurniHome homepage](docs/screenshots/home.png)

## Features

### Storefront

- Customer registration, sign-in and sign-out
- Furniture catalog with six categories and twelve sample products
- Product search and category filtering
- Product details, availability and customer reviews
- Interactive five-star rating system
- Persistent shopping cart with stock validation
- Checkout with delivery and payment selection
- Dynamic delivery fee and order total preview
- Personal account, profile editing and order history
- Customer support contact form
- Responsive, English-language interface

### Administration

- Role-based access to the administration dashboard
- Product creation, editing and deletion (subject to order history constraints)
- Inventory monitoring and low-stock indicators
- Order management with controlled status transitions
- Stock restoration when an eligible order is cancelled
- Customer message inbox and read status
- Store overview statistics

## Screenshots

| Furniture catalog | Product details |
| --- | --- |
| ![Catalog](docs/screenshots/catalog.png) | ![Product](docs/screenshots/product.png) |
| **Shopping cart** | **Checkout** |
| ![Shopping cart](docs/screenshots/cart.png) | ![Checkout](docs/screenshots/checkout.png) |
| **Customer account** | **Admin dashboard** |
| ![Account](docs/screenshots/account.png) | ![Dashboard](docs/screenshots/admin.png) |

## Technology stack

| Layer | Technology |
| --- | --- |
| Backend | Ruby 3.4.13, Ruby on Rails 8.1.4.1 |
| Database | SQLite, Active Record |
| Frontend | HTML, ERB, custom CSS |
| Interactivity | Hotwire / Turbo, Stimulus |
| Authentication | Rails authentication, bcrypt password hashing |
| Testing | Minitest |
| Development environment | Ubuntu, WSL 2, Visual Studio Code |
| Version control | Git |

## Architecture

FurniHome follows the Model–View–Controller (MVC) architecture. Active Record models manage data and validation, controllers handle application requests and business logic, and ERB templates render the user interface. Checkout uses a database transaction to keep order creation and inventory updates consistent.

```text
furnihome/
├── app/
│   ├── controllers/     # Request handling and application logic
│   ├── models/          # Data models, relationships and validations
│   ├── views/           # ERB templates and shared layouts
│   ├── assets/          # CSS stylesheets
│   └── javascript/      # Stimulus controllers
├── config/              # Routes and application configuration
├── db/                  # Migrations, seed data and image setup
├── public/images/       # Storefront and product photography
├── test/                # Controller, model and integration tests
└── docs/screenshots/    # User interface previews
```

### Database entities

The main domain models are `User`, `Category`, `Product`, `CartItem`, `Order`, `OrderItem`, `Review` and `ContactMessage`. The `Session` model supports authentication.

## Getting started

### Prerequisites

- Ruby 3.4.13
- Bundler
- SQLite 3 and its development libraries
- Git

Linux, macOS or WSL 2 is recommended for local development.

### Installation

1. Clone this repository using its HTTPS URL from GitHub's **Code** menu, then open the cloned directory.
2. Install dependencies and prepare a fresh development database:

   ```bash
   bundle install
   bin/rails db:prepare
   bin/rails runner db/product_images.rb
   ```

   The database setup loads sample furniture on a fresh database. The image script associates the included photographs with their products. Avoid re-running `db:seed` against a store with existing inventory changes: the sample seed script resets product prices and stock to demonstration values.

3. Start the application:

   ```bash
   bin/rails server
   ```

4. Open [http://localhost:3000](http://localhost:3000) and create a customer account.

### Create an administrator

Open the Rails console:

```bash
bin/rails console
```

Run the following commands in the console. Choose your own password (at least eight characters):

```ruby
require "io/console"
password = IO.console.getpass("Admin password: ")
User.create!(name: "Administrator", email_address: "admin@example.com", password: password, password_confirmation: password, admin: true)
exit
```

Sign in with the account you created and open [http://localhost:3000/admin/products](http://localhost:3000/admin/products).

## Testing

Run the complete automated test suite:

```bash
bin/rails test
```

Run the application-specific integration tests:

```bash
bin/rails test test/integration/furnihome_test.rb
```

Recorded local test results (November 29, 2026):

| Test suite | Tests | Assertions | Failures | Errors |
| --- | ---: | ---: | ---: | ---: |
| Application integration tests | 10 | 34 | 0 | 0 |
| Complete suite | 27 | 93 | 0 | 0 |

The tests cover authentication, registration, product browsing, cart operations, checkout, reviews, contact messages and customer access restrictions.

## Project status

FurniHome is an academic coursework and portfolio project, developed as a functional local demonstration of an e-commerce application.

- Online payment is a demonstration option; no real payments are processed.
- Delivery methods and rates are simulated rather than connected to shipping APIs.
- Contact messages are stored in the application database; external email delivery is not configured.
- The application has been tested locally and is not presented as a production-ready, publicly deployed store.

## Image credits

The demo storefront uses illustrative stock photography from [Unsplash](https://unsplash.com/license) and [Pexels](https://www.pexels.com/legal-pages/license). The images remain subject to their respective licenses and are used to illustrate fictional furniture listings.

---

**FurniHome — Make room for better living.**
