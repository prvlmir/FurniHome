# FurniHome

**A modern furniture e-commerce platform built with Ruby on Rails.**

Discover furniture, explore collections, manage your shopping cart and place orders through a clean, responsive storefront. FurniHome also includes an administration dashboard for managing products, inventory, orders and customer messages, with cloud-based product image uploads.

[![Live Demo](https://img.shields.io/badge/Live%20Demo-Visit%20FurniHome-34463B?style=for-the-badge&logo=render&logoColor=white)](https://furnihome.onrender.com/)

> **Demo notice:** This is an academic demonstration. Please use fictional customer and delivery information. No real payments or shipments are processed. The free hosting instance may take a minute or longer to wake up after inactivity.

![Ruby](https://img.shields.io/badge/Ruby-3.4.13-CC342D?style=flat-square&logo=ruby&logoColor=white)
![Rails](https://img.shields.io/badge/Rails-8.1.4.1-D30001?style=flat-square&logo=rubyonrails&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-Local-003B57?style=flat-square&logo=sqlite&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Production-4169E1?style=flat-square&logo=postgresql&logoColor=white)
![Render](https://img.shields.io/badge/Render-Hosting-000000?style=flat-square&logo=render&logoColor=white)
![Neon](https://img.shields.io/badge/Neon-Database-00E599?style=flat-square&logoColor=black)
![Cloudinary](https://img.shields.io/badge/Cloudinary-Image%20Storage-3448C5?style=flat-square&logo=cloudinary&logoColor=white)
![Stimulus](https://img.shields.io/badge/Stimulus-JavaScript-77E8B9?style=flat-square&logo=stimulus&logoColor=black)
![Minitest](https://img.shields.io/badge/Minitest-36%20tests%20passed-2E7D32?style=flat-square)

![FurniHome homepage](docs/screenshots/home.png)

## Features

### Storefront

- Customer registration, sign-in and sign-out
- Furniture catalog with six categories and twelve initial seed products, expandable through the admin dashboard
- Product search and category filtering
- Product details, availability and customer reviews
- Interactive five-star rating system
- Persistent shopping cart with stock validation
- Checkout with delivery and payment selection
- International phone input with country flags, searchable country codes and automatic formatting
- Client-side phone validation and server-side validation with Phonelib; valid numbers are stored in E.164 format
- Dynamic delivery fee and order total preview
- Personal account, profile editing and order history
- Customer support contact form
- Responsive, English-language interface

### Administration

- Role-based access to the administration dashboard
- Product creation, editing and deletion (subject to order history constraints)
- Product image uploads directly from the administrator’s device, without manually entering image URLs
- Drag-and-drop upload area, file selection, image preview, filename display and selection removal
- Image replacement during product editing, with existing images retained when no new file is selected
- JPEG, PNG and WebP validation with a 5 MB file size limit
- Persistent cloud image storage via Cloudinary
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

The screenshots show the original storefront and administration layout. The latest international phone input is available in the live checkout, and the image upload component is available to administrators.

## Technology stack

| Layer | Technology |
| --- | --- |
| Backend | Ruby 3.4.13, Ruby on Rails 8.1.4.1 |
| Database | SQLite (development/test), PostgreSQL (production), Active Record |
| Hosting | Render, Puma, HTTPS |
| Cloud database | Neon PostgreSQL, Frankfurt |
| Media storage | Cloudinary, Cloudinary Ruby SDK |
| Frontend | HTML, ERB, custom CSS |
| Interactivity | Hotwire / Turbo, Stimulus (including image upload preview and drag-and-drop) |
| Phone input and validation | intl-tel-input 25.3.1 (via CDN), Phonelib |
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
│   └── javascript/      # Stimulus controllers (image upload and phone input)
├── config/              # Routes and application configuration
├── db/                  # Migrations and seed data
├── public/images/       # Bundled storefront and initial product photography
├── test/                # Controller, model and integration tests
└── docs/screenshots/    # User interface previews
```

### Deployment architecture

```mermaid
flowchart LR
    U[Browser] -->|HTTPS / multipart upload| R[Render: Rails / Puma]
    G[GitHub: main branch] -->|Deployment| R
    R -->|SQL over TLS| N[(Neon PostgreSQL)]
    R -->|Authenticated image upload| C[Cloudinary]
    C -->|Secure image URL| R
    U -->|HTTPS image delivery| C
```

Development and automated tests use separate local SQLite databases. The hosted application uses PostgreSQL on Neon. Initial product photographs are included in the repository. Newly uploaded photographs are stored in Cloudinary, and their HTTPS URLs are saved in the existing `Product.image_url` field. Customer accounts, orders, reviews and other application data are stored in the cloud database. Uploaded photographs are not dependent on Render’s temporary local filesystem. Production uses in-memory caching and asynchronous in-process jobs suitable for a single-instance demonstration; unfinished jobs are not durable across restarts.

### Product image upload workflow

1. An administrator chooses or drops a JPEG, PNG or WebP file into the product form.
2. The Stimulus controller displays the filename and a local preview, and checks file type and size before submission.
3. The Rails controller verifies administrator access, validates the product and checks the uploaded file’s detected MIME type and size (maximum 5 MB).
4. The Cloudinary Ruby SDK uploads the image from the server using private credentials.
5. Rails saves the returned HTTPS image URL in `Product.image_url`; the storefront displays the image using that URL.

Existing bundled images remain supported. No additional database column or migration is required for this feature. Selecting a new file replaces the product’s image URL; removing a selection before saving does not delete the existing image.

### International phone number workflow

1. Checkout displays a searchable country selector with flags and calling codes, defaulting to Ukraine.
2. The intl-tel-input library formats and checks the entered number in the browser.
3. A Stimulus controller submits the full international number rather than just the local digits.
4. The `Order` model uses Phonelib to validate and normalize new or changed phone numbers. Invalid or empty values are rejected.
5. Valid numbers are stored in the existing `Order.phone` field in E.164 format (for example, `+380671234567`). No database migration is required.

The country selector applies to telephone numbers only; it does not change the supported delivery methods. Format validation does not verify ownership or reachability of a number. Existing orders with unchanged legacy phone values can still undergo status updates. The browser widget requires access to jsDelivr to load its assets; server-side validation remains active independently.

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

### Configure image uploads (optional for local browsing)

Create a Cloudinary account and obtain its `CLOUDINARY_URL` from the API keys section. The value has the following format (placeholders only):

```text
cloudinary://API_KEY:API_SECRET@CLOUD_NAME
```

For Bash or WSL, stop the running Rails server and set the variable without printing or recording the secret in your command history:

```bash
read -rsp "Enter CLOUDINARY_URL: " CLOUDINARY_URL
echo
export CLOUDINARY_URL
bin/rails server
```

The existing sample images and normal storefront features do not require this configuration. Uploading or replacing a product image through the administration form requires valid Cloudinary credentials. Keep the variable private and restart the server in the configured shell.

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

Run the dedicated phone validation tests:

```bash
bin/rails test test/models/order_test.rb
```

Recorded local test results (December 2, 2026):

| Test suite | Tests | Assertions | Failures | Errors |
| --- | ---: | ---: | ---: | ---: |
| Complete suite | 36 | 113 | 0 | 0 |

All 36 tests passed with zero skips in approximately 1.37 seconds. Nine model tests cover Ukrainian, Polish and German numbers, normalization to E.164, formatted input, and rejection of alphabetic, short, invalid international and empty values.

The tests cover authentication, registration, product browsing, cart operations, checkout, reviews, contact messages and customer access restrictions. Cloudinary uploads and the custom image picker were additionally checked manually during development. Creating products with uploaded images on the hosted application was also confirmed. The phone selector and successful Ukrainian and Polish checkout flows were also checked manually locally; the updated deployment was subsequently checked by the developer. The automated suite does not include dedicated browser tests for the phone selector or drag-and-drop component, or automated Cloudinary upload tests.

## Production deployment

The public demonstration is hosted at **[furnihome.onrender.com](https://furnihome.onrender.com/)**.

| Setting | Value |
| --- | --- |
| Hosting service | Render Web Service (Free) |
| Region | Frankfurt |
| Database | Neon PostgreSQL (Free) |
| Image storage | Cloudinary |
| Branch | `main` |
| Build command | `bin/render-build.sh` |
| Start command | `bin/rails server -b 0.0.0.0` |

Configure these environment variables privately in Render:

- `RAILS_ENV=production`
- `WEB_CONCURRENCY=0`
- `DATABASE_URL` — the direct Neon PostgreSQL connection URL
- `RAILS_MASTER_KEY` — the key matching the application's encrypted credentials
- `CLOUDINARY_URL` — the private Cloudinary connection string

Never commit credentials or connection strings. Initialize and seed a new production database once using a secure environment with the appropriate production variables. The build script installs dependencies, compiles assets and runs migrations; it does not reseed the database on each deploy.

Updates pushed to `main` can be deployed automatically when Render Auto-Deploy is enabled, or deployed manually from the Render dashboard. Configure `CLOUDINARY_URL` before deploying the image upload feature.

The first recorded deployment completed in 1 minute 26 seconds and the server returned HTTP 200 OK. Manual smoke testing of the hosted storefront and administration workflows was reported successful. The automated test counts above refer to the local SQLite test suite, not an automated PostgreSQL test run.

## Project status

FurniHome is an academic coursework and portfolio project, developed as a functional, publicly hosted demonstration of an e-commerce application.

- Online payment is a demonstration option; no real payments are processed.
- International phone formatting is supported, but numbers are not verified via SMS and delivery options remain unchanged.
- Delivery methods and rates are simulated rather than connected to shipping APIs.
- Contact messages are stored in the application database; external email delivery is not configured.
- The application has been tested locally and manually on the hosted demonstration. It is not intended for real commercial transactions.
- Password reset email delivery is not configured.
- The free hosting instance may sleep when inactive, causing a delayed first response. Persistent application data is stored separately in Neon and uploaded photographs in Cloudinary.
- Replacing or deleting a product does not currently remove its previous image from Cloudinary automatically. Unused assets can be managed manually in the Cloudinary Media Library.

## Image credits

The demo storefront uses illustrative stock photography from [Unsplash](https://unsplash.com/license) and [Pexels](https://www.pexels.com/legal-pages/license). The stock images remain subject to their respective licenses and are used to illustrate fictional furniture listings. Additional demonstration product images (Haven Armchair and Oakwood Coffee Table) were generated with AI and are illustrative rather than photographs of actual products.

---

**FurniHome — Make room for better living.**
