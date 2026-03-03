require 'bundler/setup'
require 'hubspot-api-client'

puts "Hubspot gem version: #{Hubspot::VERSION}"

Hubspot.configure do |config|
  config.access_token = ENV['HUBSPOT_API_KEY']
end

api = Hubspot::Crm::Deals::BasicApi.new
puts "API created: #{api.class}"
