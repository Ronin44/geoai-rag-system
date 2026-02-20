module Ai
  class EmbeddingBackfillService
    BATCH_SIZE = 10 # Process 10 records at a time
    DELAY_BETWEEN_BATCHES = 2 # seconds

    def initialize
      @embeddings_service = EmbeddingsService.new
    end

    # Process all pending embeddings
    # @return [Hash] Statistics about processing
    def process_all
      pending_chunks = KnowledgeChunk.where("metadata->>'embedding_pending' = 'true'")
      total = pending_chunks.count
      
      Rails.logger.info("Found #{total} chunks with pending embeddings")
      
      return {total: 0, success: 0, failed: 0} if total.zero?

      success_count = 0
      failed_count = 0

      pending_chunks.find_in_batches(batch_size: BATCH_SIZE) do |batch|
        batch.each do |chunk|
          if update_embedding(chunk)
            success_count += 1
          else
            failed_count += 1
          end
        end

        # Progress report
        processed = success_count + failed_count
        Rails.logger.info("Processed #{processed}/#{total} chunks (#{success_count} success, #{failed_count} failed)")
        
        # Rate limiting
        sleep(DELAY_BETWEEN_BATCHES) if processed < total
      end

      {
        total: total,
        success: success_count,
        failed: failed_count
      }
    end

    # Process a single batch of pending embeddings
    # @param limit [Integer] Number of records to process
    # @return [Hash] Statistics
    def process_batch(limit = BATCH_SIZE)
      pending_chunks = KnowledgeChunk
        .where("metadata->>'embedding_pending' = 'true'")
        .limit(limit)

      total = pending_chunks.count
      return {total: 0, success: 0, failed: 0} if total.zero?

      success_count = 0
      failed_count = 0

      pending_chunks.each do |chunk|
        if update_embedding(chunk)
          success_count += 1
        else
          failed_count += 1
        end
      end

      {
        total: total,
        success: success_count,
        failed: failed_count
      }
    end

    # Update embedding for a single chunk
    # @param chunk [KnowledgeChunk]
    # @return [Boolean] Success status
    def update_embedding(chunk)
      Rails.logger.info("Generating embedding for chunk #{chunk.id}")
      
      embedding = @embeddings_service.generate_embedding(chunk.content)
      
      unless embedding
        Rails.logger.error("Failed to generate embedding for chunk #{chunk.id}")
        return false
      end

      # Update with new embedding and clear pending flag
      metadata = chunk.metadata.dup
      metadata.delete('embedding_pending')
      metadata['embedding_generated_at'] = Time.current.iso8601

      chunk.update!(
        embedding: embedding,
        metadata: metadata
      )

      Rails.logger.info("Successfully updated embedding for chunk #{chunk.id}")
      true
    rescue => e
      Rails.logger.error("Error updating chunk #{chunk.id}: #{e.message}")
      Rails.logger.error(e.backtrace.first(5).join("\n"))
      false
    end

    # Get statistics about pending embeddings
    # @return [Hash]
    def self.statistics
      total_chunks = KnowledgeChunk.count
      pending_chunks = KnowledgeChunk.where("metadata->>'embedding_pending' = 'true'").count
      
      {
        total: total_chunks,
        pending: pending_chunks,
        completed: total_chunks - pending_chunks,
        percentage_complete: total_chunks.zero? ? 0 : ((total_chunks - pending_chunks).to_f / total_chunks * 100).round(2)
      }
    end
  end
end
