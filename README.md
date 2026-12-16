# Twitter Bookmarks

A Ruby on Rails application that connects to the Twitter/X API, retrieves a user's bookmarks, organizes them using context annotations, and gates bookmark access behind a Stripe subscription.

## Tech stack

- Ruby 3.1.3
- Ruby on Rails (main branch at the time of development)
- PostgreSQL
- Devise
- OmniAuth / Twitter OAuth
- Twitter API v2
- RestClient
- Stripe
- Pay gem
- Redis
- Hotwire / Turbo / Stimulus
- JavaScript and CSS bundling

## What this project demonstrates

- OAuth-based authentication with Twitter/X
- Persisting and refreshing third-party access tokens
- External API integration through a dedicated client
- Fetching bookmarks and author information from Twitter API v2
- Grouping/filtering bookmarks using Twitter context annotations
- Subscription-gated application features
- Stripe Checkout integration
- Stripe customer billing portal integration
- Separation of third-party HTTP communication from controller behavior

## Main flow

1. A user authenticates through Twitter/X OAuth.
2. The application creates or updates the local user and stores the provider tokens.
3. The user must have an active subscription to access bookmarks.
4. The application requests bookmarks from Twitter API v2.
5. Bookmark authors are resolved from the API response.
6. Context annotations are used to build filterable bookmark groups.

## Authentication

The application uses Devise for local account behavior and OmniAuth for Twitter/X authentication.

OAuth callback:

```text
/auth/:provider/callback
```

The callback stores:

- Twitter/X user ID
- name and nickname
- access token
- refresh token
- token expiration

## Twitter/X integration

The external API client is implemented in:

```text
app/controllers/twitter/twitter_client.rb
```

It communicates with:

```text
https://api.twitter.com/2
```

The bookmarks request includes:

- tweet context annotations
- creation date
- author expansion
- author profile image

## Bookmark filtering

Bookmarks are grouped using context annotations returned by Twitter/X.

The application builds a key from the annotation domain and entity IDs and can filter bookmarks through the `folder` query parameter.

## Billing

Stripe billing is integrated through the Pay gem.

The application supports:

- subscription checkout
- promotion codes
- subscription checks before bookmark access
- Stripe billing portal access

Relevant routes:

```text
GET/POST /checkout
GET      /billing
```

Required Stripe configuration includes an item/price identifier exposed through:

```env
ITEM_PRICE_ID=
```

Additional Stripe credentials must be configured according to the Pay/Stripe setup used by the application.

## Database

The application uses PostgreSQL.

Create and prepare the database:

```bash
bin/rails db:prepare
```

## Setup

Clone the repository:

```bash
git clone https://github.com/marcs16/twitter_bookmarks.git
cd twitter_bookmarks
```

Install dependencies:

```bash
bundle install
```

Prepare the database:

```bash
bin/rails db:prepare
```

Configure the Twitter/X OAuth credentials, Stripe credentials, and required environment variables before starting the application.

## Run

```bash
bin/rails server
```

Open:

```text
http://localhost:3000
```

## Key backend components

```text
app/controllers/bookmarks_controller.rb
app/controllers/sessions_controller.rb
app/controllers/twitter/twitter_client.rb
app/controllers/checkouts_controller.rb
app/controllers/billings_controller.rb
app/models/user.rb
```

## Notes

This is an experimental integration project built around Twitter/X bookmarks and subscription access. External provider APIs and authentication requirements may have changed since the original implementation, so current provider credentials and API access levels may need adjustment before running the full integration.

## License

This project is open source and available under the [MIT License](LICENSE).
