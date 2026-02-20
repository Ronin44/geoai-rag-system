# Full embeddings generation
require_relative 'config/environment'

puts "\n=== Starting Full Embedding Generation ==="
stats = Ai::EmbeddingBackfillService.statistics
puts "Total chunks: #{stats[:total]}"
puts "Pending: #{stats[:pending]}"
puts "Estimated time: ~#{(stats[:pending] * 2 / 60.0).round(1)} minutes"
puts "==========================================\n"

service = Ai::EmbeddingBackfillService.new
result = service.process_all

puts "\n=== Generation Complete! ==="
puts "Total processed: #{result[:total]}"
puts "Successful: #{result[:success]}"
puts "Failed: #{result[:failed]}"

puts "\n=== Final Statistics ==="
stats = Ai::EmbeddingBackfillService.statistics
puts "Total chunks: #{stats[:total]}"
puts "Completed: #{stats[:completed]}"
puts "Pending: #{stats[:pending]}"
puts "Progress: #{stats[:percentage_complete]}%"
puts "=========================\n"
