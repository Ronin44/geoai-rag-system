# Test vector search with real embeddings
require_relative 'config/environment'

puts "\n=== Testing Vector Search ==="

# Generate embedding for test query
query = 'правила публикации отзывов Яндекс'
puts "\nQuery: #{query}"
puts "Generating embedding..."

service = Ai::EmbeddingsService.new
query_embedding = service.generate_embedding(query)

unless query_embedding
  puts "❌ Failed to generate query embedding"
  exit 1
end

puts "✓ Query embedding generated (#{query_embedding.size} dimensions)"

# Search for similar chunks
puts "\nSearching for similar content..."
similar_chunks = KnowledgeChunk
  .expert_tips
  .nearest_neighbors(:embedding, query_embedding, distance: "cosine")
  .limit(5)

puts "\n=== Top 5 Similar Chunks ==="
similar_chunks.each_with_index do |chunk, i|
  puts "\n#{i + 1}. Score: #{chunk.neighbor_distance.round(4)}"
  puts "   Content: #{chunk.content[0..100]}..."
  puts "   Category: #{chunk.category}"
  puts "   Source: #{chunk.source}"
end

puts "\n=========================\n"
