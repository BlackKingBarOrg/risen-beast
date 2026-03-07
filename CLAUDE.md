# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Altered Beast is a Rails 8.0.4 forum application, migrated from Rails 2.3.3. Features: i18n support, multi-site tenancy, user state machines, forum authorization (public/private/invitation).

## Key Commands

```bash
# Setup
bin/rails db:create db:migrate
bin/rails db:seed              # Interactive setup: creates site + admin user

# Server
bin/rails server

# Tests (RSpec)
bundle exec rspec              # Run all specs (242 examples)
bundle exec rspec spec/models/ # Run model specs only (150 examples)
bundle exec rspec spec/controllers/ # Run controller specs (92 examples)
bundle exec rspec spec/models/user_spec.rb         # Single spec file
bundle exec rspec spec/models/user_spec.rb:42      # Single example by line
```

## Architecture

### Multi-site Tenancy

Every major model (User, Forum, Topic, Post) belongs to a `Site` via `site_id`. The `current_site` method on controllers scopes all queries via `Site.find_by_host(request.host)`. Sites are identified by hostname; blank host acts as default. A `Site::UndefinedError` redirects to site creation.

### Domain Model

- **Site** has many Forums, Users, Topics, Posts (with counter caches)
- **Forum** has many Topics and Posts; has `state` (public/private/invitation); uses `friendly_id` for slugs; `acts_as_list` for ordering
- **Topic** belongs to Forum and User; tracks `last_post_id`, `last_user_id`, `last_updated_at`; supports sticky/locked; uses `friendly_id` scoped to forum
- **Post** belongs to Topic, Forum, and User; body is rendered to `body_html` via RedCloth (Textile)
- **User** has AASM state machine (passive -> pending -> active, can be suspended/deleted); uses `has_secure_password` (bcrypt); `friendly_id` scoped to site
- **Moderatorship** join model: User moderates Forum
- **Monitorship** join model: User monitors Topic (with `active` boolean)

### User Concerns Pattern

`User` uses `ActiveSupport::Concern` modules in `app/models/user/`:
- `states.rb` - AASM state machine + `User.authenticate` class method
- `activation.rb` - Account activation, remember me tokens, first-user auto-activation
- `posting.rb` - `post()`, `reply()`, `revise()` methods
- `validation.rb` - `has_secure_password`, validations, first-user-as-admin
- `editable.rb` - `editable_by?` permission check (included by Topic and Post too)

### Authentication

Custom `Authentication` concern in `app/controllers/concerns/authentication.rb`. Session + cookie-based. `login_required` before_action on ApplicationController for `:new, :edit, :create, :update, :destroy`. Controllers override with `skip_before_action` or `admin_required` as needed.

### Key Gems

- `aasm` - User state machine
- `friendly_id` - SEO slugs for forums, topics, users
- `pagy` - Pagination (with overflow handling)
- `acts_as_list` - Forum ordering
- `RedCloth` - Textile markup rendering
- `turbo-rails` + `stimulus-rails` - Modern JS (Hotwire)

### Test Setup

- RSpec 7 with FactoryBot
- Factories in `spec/factories/` (sites, users, forums, topics, posts, moderatorships, monitorships)
- Request specs in `spec/controllers/` (type: :request)
- Login helper: `post session_path, params: { login: u.login, password: "test1234" }`
- Site factory defaults to `host: ""` (default site matches any hostname in tests)
- `use_transactional_fixtures = true`

### I18n

Locales in `config/locales/`: English (`en.yml`) and German (`de.yml`). Language set via `before_action :set_language` in ApplicationController.

### HTML Formatting

Posts and user bios use `formats_attributes` (defined in `app/models/concerns/html_formatting.rb`) which renders body to `body_html` using RedCloth (Textile) with `Rails::HTML::SafeListSanitizer`.

### Notable Rails 8 Config

- `raise_on_missing_callback_actions = false` in test/dev environments (required because ApplicationController's `login_required` lists actions that don't exist in all child controllers)
- Pagy overflow mode `:last_page` to handle page > max gracefully
