# Twitter Bookmarks

Twitter Bookmarks is a Ruby on Rails application that connects to the Twitter/X API, retrieves a user's bookmarks, organizes them using context annotations, and restricts bookmark access to users with an active Stripe subscription.

## Demo walkthrough

The full workflow runs locally with the Twitter/X and Stripe credentials described below; it requires a user with an active subscription and access to the bookmarks endpoint.

1. Complete [setup](#setup), configure provider credentials, start Redis and Rails, and sign in through Twitter/X.
2. Open bookmarks to retrieve the user's saved posts.
3. Select a context-annotation folder to filter the displayed posts.
4. Use checkout and the billing portal to manage subscription access.

For example, a post annotated with domain ID `10`, entity ID `20`, and entity name `Ruby` appears under the folder key `10-20`. Filtering with `?folder=10-20` matches that annotation. This is an illustrative example; the labels and IDs depend on the provider response.

### Design decision

The Twitter client delegates token refresh to a dedicated service before making requests. This keeps refresh behavior separate from bookmark retrieval. Bookmark folders are derived from context annotations returned by the provider, so their availability depends on that data.

## Features

- Twitter/X OAuth authentication
- Automatic access-token refresh using the stored OAuth refresh token
- Twitter/X API v2 bookmark retrieval
- Bookmark filtering using context annotations
- Stripe subscription checkout
- Stripe billing portal
- Subscription-based access control

## Tech stack

- Ruby 3.1.7
- Rails 7.1.4
- PostgreSQL
- Devise
- OmniAuth
- Twitter API v2
- RestClient
- Stripe
- Pay
- Redis
- Hotwire / Turbo / Stimulus
- JavaScript and CSS bundling

## Requirements

- Ruby 3.1.7
- PostgreSQL
- Redis
- Twitter/X OAuth credentials
- Stripe credentials

## Environment variables

Database:

```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=bookmarks_twitter_development
DB_NAME_TEST=bookmarks_twitter_test
DB_USERNAME=postgres
DB_PASSWORD=
```

Twitter/X OAuth:

```env
TWITTER_CLIENT_ID=
TWITTER_CLIENT_SECRET=
```

Stripe:

```env
ITEM_PRICE_ID=
```

Additional Stripe credentials required by Pay should also be configured for the environment.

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

Create the local environment file:

```bash
cp .env.example .env
```

Prepare the database:

```bash
bin/rails db:prepare
```

## Authentication

The application uses Devise for local user behavior and OmniAuth for Twitter/X OAuth.

OAuth callback:

```text
/auth/twitter2/callback
```

The application stores:

- Twitter/X user ID
- name
- nickname
- access token
- refresh token
- token expiration

Expired access tokens are refreshed through `Twitter::TokenRefresher` before API requests when a refresh token is available.

## Twitter/X integration

The Twitter/X API client is located at:

```text
app/services/twitter/client.rb
```

The reusable HTTP client is located at:

```text
app/services/http/base_client.rb
```

The bookmarks request uses Twitter API v2:

```text
https://api.twitter.com/2/users/:id/bookmarks
```

Requested fields include:

- context annotations
- creation date
- author expansion
- author profile image

## Bookmark filtering

Bookmarks are grouped using context annotations returned by Twitter/X.

The application builds a key from the annotation domain and entity IDs and can filter bookmarks with the `folder` query parameter.

## Billing

Stripe billing is integrated through the Pay gem.

The application supports:

- subscription checkout
- promotion codes
- subscription checks before bookmark access
- Stripe billing portal access

Relevant routes:

```text
GET  /checkout
POST /checkout
GET  /billing
```

## Run

Start Redis:

```bash
redis-server
```

Start Rails:

```bash
bin/rails server
```

Open:

```text
http://localhost:3000
```

## Project structure

```text
app/
  controllers/
    application_controller.rb
    bookmarks_controller.rb
    sessions_controller.rb
    checkouts_controller.rb
    billings_controller.rb
  models/
    user.rb
  services/
    http/
      base_client.rb
    twitter/
      client.rb
      token_refresher.rb
```

## Tests

Run the RSpec suite:

```bash
bundle exec rspec
```

The test suite covers the Twitter API client, OAuth token refresh behavior, bookmark subscription access, session logout, and user Stripe metadata.

## Continuous integration

GitHub Actions prepares PostgreSQL and runs the RSpec suite on pushes and pull requests.

## Notes

Twitter/X API access levels and OAuth requirements may change over time. Valid provider credentials and sufficient API access are required to use the bookmarks endpoint.

## License

This project is open source and available under the [MIT License](LICENSE).
