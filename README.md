markdown
# Empire Flippers Marketplace Integration

This Ruby on Rails application integrates with the Empire Flippers Public API to fetch marketplace listings, store them in a PostgreSQL database, and synchronize them as "Deals" in a HubSpot developer account.

## Features

*   **Automated Data Fetching:** Uses a background job (`FetchListingsJob`) to retrieve "For Sale" listings from the Empire Flippers API.
*   **Scheduled Execution:** Leverages `sidekiq-scheduler` to run the fetch job once per day.
*   **Data Persistence:** Stores listing data (including raw JSON) in a `listings` PostgreSQL table.
*   **HubSpot Integration:** Automatically creates "Deal" objects in HubSpot for each new "For Sale" listing via a dedicated service (`HubspotDealService`).
*   **Duplicate Prevention:** Checks for existing HubSpot deals by name before creating a new one to avoid duplicates.
*   **Testing:** Includes RSpec tests for the background job and the HubSpot service, using WebMock to stub external API calls.

## Prerequisites

Before you begin, ensure you have the following installed:

*   **Ruby:** Version 3.2 or higher (check `.ruby-version` or `Gemfile`)
*   **Rails:** Version 7.0 or higher
*   **PostgreSQL:** A running PostgreSQL server
*   **Redis:** Required for Sidekiq
*   **HubSpot Developer Account:** With API access (see setup instructions below)

## Setup Instructions

Follow these steps to get the application running on your local machine.

### 1. Clone the Repository

git clone [<repository-url>](https://github.com/nimplay/empire_flippers_challenge.git)

### 2. Install Dependencies

bundle install

### 3. Configure Environment Variables

This application uses environment variables to manage sensitive information like API keys.

- 1. Copy the example environment file:

-- cp .env.example .env

- 2. Open the .env file and add your HubSpot API key:

-- dotenv
-- HUBSPOT_API_KEY=your_actual_hubspot_api_key_here
-- REDIS_URL=redis://localhost:6379/0
-- HUBSPOT_ACCESS_TOKEN=your_hubspot_private_app_token_here
-- DB_USERNAME=postgres
-- DB_PASSWORD=your_postgres_password
-- DB_HOST=localhost

### 4. Database Setup

#### Create and migrate the PostgreSQL database:
rails db:create
rails db:migrate

### 5. Start the Application Services

You'll need to run three processes for the full application.

- Terminal 1: Rails Server

rails server

- Terminal 2: Redis

redis-server

- Terminal 3: Sidekiq

bundle exec sidekiq

### 6. Run the Data Fetch Job Manually

- To test the integration immediately, you can trigger the job manually:

rails runner "FetchListingsJob.new.perform"

- Or using the provided Rake task:

rails empire_flippers:fetch_listings


### 7. Running Tests

Execute the RSpec test suite to ensure everything is working correctly:


bundle exec rspec

For a more detailed output:

bundle exec rspec --format documentation


## HubSpot Setup

This application requires a HubSpot developer account and API key.

* Go to the HubSpot Developer Portal and create a developer account (or log in).

* Within your account, create a Test Account.

* Name your test account following the convention: EF Interview Account - [Your Name].

* Navigate to the "Development" area of your test account.

* Create a new API Key and copy it.

* Add this key to your .env file as HUBSPOT_API_KEY.

## Inviting the Interviewer

To allow the interviewer (Ben) to verify the Deals created by this application:

* In your HubSpot Test Account, go to Settings > Users & Teams > Users.

* Click "Create User" and invite beng+test@empireflippers.com.

* Assign them a "Core Seat" with at least View access to Deals.

## Project Structure

* app/jobs/fetch_listings_job.rb: The main background job that fetches data from the Empire Flippers API and orchestrates saving to the DB and HubSpot.

* app/models/listing.rb: The ActiveRecord model for the listings table.

* app/services/hubspot_deal_service.rb: A service object encapsulating all logic for interacting with the HubSpot API (searching, creating deals).

* config/sidekiq.yml: Configuration file for Sidekiq, including the job's daily schedule.

* lib/tasks/empire_flippers.rake: Rake tasks for manually triggering the fetch job and viewing stats.

* spec/jobs/fetch_listings_job_spec.rb: RSpec tests for the background job.

* spec/services/hubspot_deal_service_spec.rb: RSpec tests for the HubSpot service.

### Key Decisions & Answers for the Interview

#### How do you prevent duplicate deals in HubSpot?
The HubspotDealService first performs a search using the HubSpot API, filtering by the exact dealname (e.g., "Listing 12345"). If an existing deal is found, the service returns it without creating a new one. This check happens before every creation attempt.

####  What happens if the HubSpot API fails?
The service methods (search_deal_by_name, create_deal) are wrapped in begin...rescue blocks. If an API call fails, the error is logged to the console (for debugging), and the method returns nil. This prevents a single failed HubSpot call from crashing the entire background job, allowing other listings to be processed. For a production system, this could be enhanced with retry logic or by sending the error to an external monitoring service.

####  Why use this pattern (Job + Service Object)?
Separation of Concerns: The FetchListingsJob is responsible for the orchestration workflow: fetching data, iterating, and calling other components. The HubspotDealService is solely responsible for the details of interacting with HubSpot's API. This makes the code easier to read, test, and maintain.

Testability: Service objects are simple Ruby classes that can be easily unit-tested by mocking the HubSpot API client.

Reusability: The HubspotDealService could be reused in other parts of the application (e.g., a manual trigger in an admin panel) without duplicating code.
