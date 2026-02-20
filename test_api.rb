require 'dotenv'
Dotenv.load!

require 'openai'
require 'json'

puts "Testing ProxyAPI connection..."
puts "API Key: #{ENV['OPENAI_API_KEY']&.[](0..19)}..."
puts "API Key length: #{ENV['OPENAI_API_KEY']&.length}"
puts "API Base: #{ENV['OPENAI_API_BASE']}"

client = OpenAI::Client.new(
  access_token: ENV['OPENAI_API_KEY'],
  uri_base: ENV['OPENAI_API_BASE']
)

begin
  response = client.embeddings(
    parameters: {
      model: "text-embedding-3-small",
      input: "test"
    }
  )
  
  puts "\nResponse received!"
  puts "Response keys: #{response.keys.inspect}"
  
  if response['data']
    embedding = response['data'][0]['embedding']
    puts "Embedding size: #{embedding.size}"
    puts "First 3 values: #{embedding.first(3).inspect}"
    puts "\n✓ SUCCESS!"
  else
    puts "No data in response"
    puts response.inspect
  end
rescue => e
  puts "\n✗ ERROR: #{e.class} - #{e.message}"
  puts e.backtrace.first(5)
end
