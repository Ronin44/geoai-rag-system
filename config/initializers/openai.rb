# Load environment variables
require 'dotenv/load'

OpenAI.configure do |config|
  config.access_token = ENV.fetch("OPENAI_API_KEY", "")
  config.uri_base = ENV.fetch("OPENAI_API_BASE", "https://api.proxyapi.ru/openai/v1")
  config.request_timeout = 30
end

Rails.logger.info("OpenAI configured with base: #{OpenAI.configuration.uri_base}")
