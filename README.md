# FurniHome

**A modern furniture e-commerce platform built with Ruby on Rails.**

Discover furniture, explore collections, manage your shopping cart and place orders through a clean, responsive storefront. FurniHome also includes an administration dashboard for managing products, inventory, orders and customer messages.

[![Live Demo](https://img.shields.io/badge/Live%20Demo-Visit%20FurniHome-34463B?style=for-the-badge&logo=render&logoColor=white)](https://furnihome.onrender.com/)

> **Demo notice:** This is an academic demonstration. Please use fictional customer and delivery information. No real payments or shipments are processed. The free hosting instance may take a minute or longer to wake up after inactivity.

![Ruby](https://img.shields.io/badge/Ruby-3.4.13-CC342D?style=flat-square&logo=ruby&logoColor=white)
![Rails](https://img.shields.io/badge/Rails-8.1.4.1-D30001?style=flat-square&logo=rubyonrails&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-Local-003B57?style=flat-square&logo=sqlite&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Production-4169E1?style=flat-square&logo=postgresql&logoColor=white)
![Render](https://img.shields.io/badge/Render-Hosting-000000?style=flat-square&logo=render&logoColor=white)
![Neon](https://img.shields.io/badge/Neon-Database-00E599?style=flat-square&logoColor=black)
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
| Database | SQLite (development/test), PostgreSQL (production), Active Record |
| Hosting | Render, Puma, HTTPS |
| Cloud database | Neon PostgreSQL, Frankfurt |
| Frontend | HTML, ERB, custom CSS |
| Interactivity | Hotwire / Turbo, Stimulus |
| Authentication | Rails authentication, bcrypt password hashing |
| Testing | Minitest |
| Development environment | Ubuntu, WSL 2, Visual Studio Code |
| Version control | Git, GitHub |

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
├── db/                  # Migrations and seed data
├── public/images/       # Storefront and product photography
├── test/                # Controller, model and integration tests
└── docs/screenshots/    # User interface previews
```

### Deployment architecture

```mermaid
flowchart LR
    U[Browser] -->|HTTPS| R[Render: Rails / Puma]
    G[GitHub: main branch] -->|Deployment| R
    R -->|SQL over TLS| N[(Neon PostgreSQL)]
```

Development and automated tests use separate local SQLite databases. The hosted application uses PostgreSQL on Neon. Product photographs are included in the repository, while customer accounts, orders, reviews and other application data are stored in the cloud database. Production uses in-memory caching and asynchronous in-process jobs suitable for a single-instance demonstration; unfinished jobs are not durable across restarts.

### Database entities

The main domain models are `User`, `Category`, `Product`, `CartItem`, `Order`, `OrderItem`, `Review` and `ContactMessage`. The `Session` model supports authentication.

## Getting started

### Prerequisites

- Ruby 3.4.13
- Bundler
- SQLite 3 and its development libraries
- PostgreSQL client development libraries (for the `pg` gem, if required by the platform)
- Git

Linux, macOS or WSL 2 is recommended for local development.

### Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/prvlmir/FurniHome.git
   cd FurniHome
   ```
2. Install dependencies and prepare a fresh development database:

   ```bash
   bundle install
   bin/rails db:prepare
   ```

   The database setup loads sample furniture and its image paths on a fresh database. The seed script preserves existing product prices and stock, but may recreate deleted or renamed sample products; use it for initial setup.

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

## Production deployment

The public demonstration is hosted at **[furnihome.onrender.com](https://furnihome.onrender.com/)**.

| Setting | Value |
| --- | --- |
| Hosting service | Render Web Service (Free) |
| Region | Frankfurt |
| Database | Neon PostgreSQL (Free) |
| Branch | `main` |
| Build command | `bin/render-build.sh` |
| Start command | `bin/rails server -b 0.0.0.0` |

Configure these environment variables privately in Render:

- `RAILS_ENV=production`
- `WEB_CONCURRENCY=0`
- `DATABASE_URL` — the direct Neon PostgreSQL connection URL
- `RAILS_MASTER_KEY` — the key matching the application's encrypted credentials

Never commit credentials or connection strings. Initialize and seed a new production database once using a secure environment with the appropriate production variables. The build script installs dependencies, compiles assets and runs migrations; it does not reseed the database on each deploy.

The first recorded deployment completed in 1 minute 26 seconds and the server returned HTTP 200 OK. Manual smoke testing of the hosted storefront and administration workflows was reported successful. The automated test counts above refer to the local SQLite test suite, not an automated PostgreSQL test run.

## Project status

FurniHome is an academic coursework and portfolio project, developed as a functional, publicly hosted demonstration of an e-commerce application.

- Online payment is a demonstration option; no real payments are processed.
- Delivery methods and rates are simulated rather than connected to shipping APIs.
- Contact messages are stored in the application database; external email delivery is not configured.
- The application has been tested locally and manually on the hosted demonstration. It is not intended for real commercial transactions.
- Password reset email delivery is not configured.
- The free hosting instance may sleep when inactive, causing a delayed first response. Persistent application data is stored separately in Neon.

## Image credits

The demo storefront uses illustrative stock photography from [Unsplash](https://unsplash.com/license) and [Pexels](https://www.pexels.com/legal-pages/license). The images remain subject to their respective licenses and are used to illustrate fictional furniture listings.

---

**FurniHome — Make room for better living.**
