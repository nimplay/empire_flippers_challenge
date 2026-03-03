# app/services/hubspot_deal_service.rb
class HubspotDealService
  def self.create_or_update_deal_for_listing(listing)
    existing_deal = search_deal_by_name("Listing #{listing.listing_number}")
    return existing_deal if existing_deal.present?
    create_deal(listing)
  end

  private

  def self.search_deal_by_name(deal_name)
    api = Hubspot::Crm::Deals::SearchApi.new
    body = {
      filter_groups: [{
        filters: [{
          property_name: 'dealname',
          operator: 'EQ',
          value: deal_name
        }]
      }]
    }
    result = api.do_search(body: body)
    result.results.first
  rescue => e
    puts "Error searching HubSpot: #{e.message}"
    nil
  end

  def self.create_deal(listing)
    api = Hubspot::Crm::Deals::BasicApi.new
    body = {
      properties: {
        dealname: "Listing #{listing.listing_number}",
        amount: listing.listing_price.to_s,
        closedate: (Time.current + 30.days).iso8601,
        description: listing.summary || "Listing from Empire Flippers"
      }
    }

    api.create(body: body)
  rescue => e
    puts "Error creating HubSpot deal: #{e.message}"
    nil
  end
end
