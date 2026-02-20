namespace :embeddings do
  desc "Generate embeddings for all pending knowledge chunks"
  task backfill: :environment do
    puts "Starting embedding backfill process..."
    puts "Statistics before: #{Ai::EmbeddingBackfillService.statistics.inspect}"
    
    service = Ai::EmbeddingBackfillService.new
    result = service.process_all
    
    puts "\nBackfill complete!"
    puts "Total processed: #{result[:total]}"
    puts "Successful: #{result[:success]}"
    puts "Failed: #{result[:failed]}"
    puts "\nStatistics after: #{Ai::EmbeddingBackfillService.statistics.inspect}"
  end

  desc "Process a single batch of pending embeddings"
  task batch: :environment do
    limit = ENV['LIMIT']&.to_i || 10
    
    puts "Processing batch of #{limit} embeddings..."
    puts "Statistics before: #{Ai::EmbeddingBackfillService.statistics.inspect}"
    
    service = Ai::EmbeddingBackfillService.new
    result = service.process_batch(limit)
    
    puts "\nBatch complete!"
    puts "Total processed: #{result[:total]}"
    puts "Successful: #{result[:success]}"
    puts "Failed: #{result[:failed]}"
    puts "\nStatistics after: #{Ai::EmbeddingBackfillService.statistics.inspect}"
  end

  desc "Show embedding statistics"
  task stats: :environment do
    stats = Ai::EmbeddingBackfillService.statistics
    
    puts "\n=== Embedding Statistics ==="
    puts "Total chunks: #{stats[:total]}"
    puts "Completed: #{stats[:completed]}"
    puts "Pending: #{stats[:pending]}"
    puts "Progress: #{stats[:percentage_complete]}%"
    puts "========================\n"
  end
end
