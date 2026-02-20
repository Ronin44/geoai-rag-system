# Test AI Embeddings Service with detailed error output
$stdout.sync = true
$stderr.sync = true

puts "=== Testing Ai::EmbeddingsService ==="
puts "OpenAI Config:"
puts "  API Base: #{OpenAI.configuration.uri_base}"
puts "  API Key present: #{OpenAI.configuration.access_token ? 'YES' : 'NO'}"

begin
  puts "\nGenerating embedding for: 'Тестовая фраза для вектора'"
  service = Ai::EmbeddingsService.new
  embedding = service.generate_embedding("Тестовая фраза для вектора")
  
  if embedding
    puts "\n✓ SUCCESS! Embedding generated"
    puts "  Vector size: #{embedding.size}"
    puts "  First 3 values: #{embedding.first(3).inspect}"
    puts "  Last 3 values: #{embedding.last(3).inspect}"
    
    # Test database creation
    puts "\n=== Testing Database Creation ==="
    location = Location.first_or_create!(
      name: 'Test Location',
      latitude: 55.7558,
      longitude: 37.6173
    )
    puts "✓ Location created: #{location.name} (ID: #{location.id})"
    
    chunk = KnowledgeChunk.create!(
      content: 'Тестовая фраза для вектора',
      embedding: embedding,
      location: location,
      source: 'test'
    )
    puts "✓ KnowledgeChunk created (ID: #{chunk.id})"
    puts "  Content: #{chunk.content}"
    puts "  Embedding present: #{chunk.embedding ? 'YES' : 'NO'}"
    
    puts "\n=== ALL TESTS PASSED ==="
  else
    puts "\n✗ FAILED: Embedding is nil"
  end
rescue => e
  puts "\n✗ ERROR: #{e.class} - #{e.message}"
  puts e.backtrace.first(10).join("\n")
end
