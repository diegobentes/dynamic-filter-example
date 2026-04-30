# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Development Environment

This project uses Docker via [Dip](https://github.com/bibendi/dip) for consistent local development.

```bash
dip provision          # First-time setup: build images, bundle, migrate, seed
dip server             # Start the dev server at localhost:3000
dip rails <command>    # Run any rails command (e.g. dip rails console)
dip bash               # Open a shell inside the container
dip bundle install     # Install gems after Gemfile changes
```

## Common Commands

```bash
# Tests (run inside container)
dip rails test                        # Full test suite
dip rails test test/models/hotel_test.rb  # Single test file
dip rails test test/models/hotel_test.rb:12  # Single test by line

# Database
dip rails db:migrate
dip rails db:seed

# Code quality
dip rails brakeman                    # Security scan
dip bundle exec rubocop               # Linting (rubocop-rails-omakase)
```

## Architecture

### Domain Model

Nested resource hierarchy: **Hotel → Room** and **Hotel → Reservation → Guest**, with many-to-many joins via `ReservationRoom` and `GuestRoom`.

- `Reservation` calculates `nights` and `total_price` dynamically from associated rooms and dates.
- `check_out` must be after `check_in` (validated on the model).

### Routes

```ruby
root "hotels#index"
resources :hotels do
  resources :rooms, except: [:show]
  resources :reservations do
    resources :guests, except: [:show]
    member { patch :assign_rooms }
  end
end
```

No `show` action for rooms or guests — they are viewed in the parent resource context.

### Core Concerns

**`Filterable` (app/models/concerns/filterable.rb)** — The central piece of this project. Included in all models. Provides `filter_by(params)` which builds safe ActiveRecord queries:
- String columns: ILIKE
- Hash operator syntax: `{ column: { gte: value } }` → supports `:eq`, `:neq`, `:gt`, `:gte`, `:lt`, `:lte`, `:like`, `:not_null`, `:null`
- Association filters via nested hash with `joins()` + `where()`
- Column names are whitelisted against `column_names` to prevent SQL injection
- Auto-casts `YYYY-MM-DD` strings to date/datetime

**`Sortable` (app/controllers/concerns/sortable.rb)** — Included in all controllers. Supports `params[:sort]` as `"column"` or `"association.column"`.

**`Pageable` (app/controllers/concerns/pageable.rb)** — Wraps Pagy. Reads `params[:per_page]` (max 100, default 25).

### Stimulus Controllers

- **FilterFormController** — Debounced (400ms) text inputs, immediate submit on select/date changes, resets `page` param on filter change.
- **ReservationFormController** — Real-time price calculation (nights × selected room prices), reads `data-price` attributes on room checkboxes.

### Stack Notes

- **Asset pipeline**: Propshaft + Importmap (no Node build step; JS is authored directly as ESM).
- **Hotwire**: Turbo + Stimulus. No React or Vue.
- **Caching / jobs / websockets**: Solid Cache, Solid Queue, Solid Cable (all database-backed, no Redis).
- **Pagination**: Pagy 9.x (overflow → `:last_page`).
- **i18n**: Room types and reservation statuses are translated via `I18n.t("room_types.#{room_type}")` / `I18n.t("reservation_statuses.#{status}")`.
- **Locale**: Application timezone is `America/Sao_Paulo`; UI language is Portuguese.
