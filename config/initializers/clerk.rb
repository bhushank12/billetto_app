require 'clerk'

Clerk.configure do |config|
  config.secret_key = ENV['CLERK_SECRET_KEY']
  config.publishable_key = ENV['CLERK_PUBLISHABLE_KEY']

  config.debug = true
  config.logger = Logger.new($stdout)

  config.excluded_routes = ['/health', '/public/*']
  config.cache_store = Rails.cache
end
