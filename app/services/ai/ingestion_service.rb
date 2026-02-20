module Ai
  class IngestionService
    CHUNK_SIZE = 1000 # characters per chunk
    OVERLAP = 100 # overlap between chunks

    def initialize
      @embeddings_service = EmbeddingsService.new
    end

    # Ingest large text and split into chunks
    # @param text [String] large text to ingest
    # @param location [Location] associated location
    # @param category [String] category: expert_tips, geo_rules, best_practices
    # @param source [String] source of the text
    # @param skip_embeddings [Boolean] skip API calls for faster import (generate embeddings later)
    # @return [Array<KnowledgeChunk>] created chunks
    def ingest(text:, location:, category: 'general', source: nil, skip_embeddings: false)
      return [] if text.blank?

      chunks = split_text(text)
      
      chunks.map do |chunk_text|
        embedding = if skip_embeddings
          Array.new(1536, 0.0) # Placeholder embedding
        else
          @embeddings_service.generate_embedding(chunk_text)
        end
        
        next unless embedding

        KnowledgeChunk.create!(
          content: chunk_text,
          embedding: embedding,
          location: location,
          category: category,
          source: source,
          metadata: {
            original_length: text.length,
            chunk_index: chunks.index(chunk_text),
            total_chunks: chunks.size,
            embedding_pending: skip_embeddings
          }
        )
      end.compact
    end

    # Ingest expert tips
    def ingest_expert_tips(text:, location:, source: nil)
      ingest(
        text: text,
        location: location,
        category: 'expert_tips',
        source: source
      )
    end

    # Ingest geo rules
    def ingest_geo_rules(text:, location:, source: nil)
      ingest(
        text: text,
        location: location,
        category: 'geo_rules',
        source: source
      )
    end

    # Ingest best practices
    def ingest_best_practices(text:, location:, source: nil)
      ingest(
        text: text,
        location: location,
        category: 'best_practices',
        source: source
      )
    end

    private

    def split_text(text)
      return [text] if text.length <= CHUNK_SIZE

      chunks = []
      start_pos = 0

      while start_pos < text.length
        end_pos = [start_pos + CHUNK_SIZE, text.length].min
        
        # Try to break at sentence boundary
        if end_pos < text.length
          sentence_break = text.rindex(/[.!?]\s+/, end_pos)
          if sentence_break && sentence_break > start_pos
            end_pos = sentence_break + 1
          end
          end_pos = [end_pos, text.length].min
        end

        chunk = text[start_pos...end_pos].strip
        chunks << chunk if chunk.present?
        
        # Ensure we always advance by at least 1 character to avoid infinite loop
        new_start = end_pos - OVERLAP
        start_pos = [new_start, start_pos + 1].max
      end

      chunks
    end
  end
end
