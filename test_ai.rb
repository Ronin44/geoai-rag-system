# Test AI Embeddings Service
puts "Testing Ai::EmbeddingsService..."

begin
  embedding = Ai::EmbeddingsService.generate("Тестовая фраза для вектора")
  
  if embedding
    puts "✓ Embedding generated successfully!"
    puts "Vector size: #{embedding.size}"
    puts "First 5 values: #{embedding.first(5).inspect}"
    puts "Last 5 values: #{embedding.last(5).inspect}"
    
    # Save to file for later use
    File.write('test_embedding.json', embedding.to_json)
    puts "✓ Embedding saved to test_embedding.json"
  else
    puts "✗ Failed to generate embedding"
  end
rescue => e
  puts "✗ Error: #{e.message}"
  puts e.backtrace.first(5)
end
