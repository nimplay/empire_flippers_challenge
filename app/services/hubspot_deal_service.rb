require 'hubspot-api-client'

class HubspotDealService
  def self.create_or_update_deal_for_listing(listing)
    # client = Hubspot::Client.new(access_token: ENV['HUBSPOT_API_KEY'])
    client = Hubspot::Client.new(access_token: ENV['HUBSPOT_ACCESS_TOKEN'])
    existing_deal = search_deal_by_name(client, "Listing #{listing.listing_number}")
    return existing_deal if existing_deal.present?

    create_deal(client, listing)
  end

  def self.search_deal_by_name(client, deal_name)
    begin
      api = client.crm.deals.search_api
      body = {
        filter_groups: [{
          filters: [{
            property_name: 'dealname',
            operator: 'EQ',
            value: deal_name
          }]
        }]
      }

      results = api.do_search(body: body)
      results.results.first
    rescue => e
      puts "Error searching HubSpot: #{e.message}"
      nil
    end
  end

  def self.create_deal(client, listing)
    begin
      api = client.crm.deals.basic_api
      body = {
        properties: {
          dealname: "Listing #{listing.listing_number}",
          amount: listing.listing_price.to_s,
          closedate: (Time.current + 30.days).iso8601,
          description: listing.summary || "Listing from Empire Flippers"
        }
      }

      deal = api.create(body: body)
      puts "✅ Deal created for Listing #{listing.listing_number}"
      deal
    rescue => e
      puts "Error creating HubSpot deal: #{e.message}"
      nil
    end
  end
end
