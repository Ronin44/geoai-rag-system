# Quick test script for embeddings
require_relative 'config/environment'

puts "\n=== Embedding Statistics ==="
stats = Ai::EmbeddingBackfillService.statistics
puts "Total chunks: #{stats[:total]}"
puts "Completed: #{stats[:completed]}"
puts "Pending: #{stats[:pending]}"
puts "Progress: #{stats[:percentage_complete]}%"
puts "========================\n"

puts "\nStarting batch processing (10 chunks)..."
service = Ai::EmbeddingBackfillService.new
result = service.process_batch(10)

puts "\nBatch complete!"
puts "Success: #{result[:success]}"
puts "Failed: #{result[:failed]}"

puts "\n=== Updated Statistics ==="
stats = Ai::EmbeddingBackfillService.statistics
puts "Total chunks: #{stats[:total]}"
puts "Completed: #{stats[:completed]}"
puts "Pending: #{stats[:pending]}"
puts "Progress: #{stats[:percentage_complete]}%"
puts "========================\n"
