module Ai
  class EmbeddingsService
    def initialize
      @client = OpenAI::Client.new
    end

    def generate_embedding(text)
      Rails.logger.info("Generating embedding for: #{text[0..50]}...")
      
      response = @client.embeddings(
        parameters: {
          model: "text-embedding-3-small",
          input: text
        }
      )

      Rails.logger.info("Response: #{response.inspect}")
      
      # Handle different response formats
      embedding = response.dig("data", 0, "embedding") || 
                  response.dig(:data, 0, :embedding)
      
      Rails.logger.info("Embedding size: #{embedding&.size}")
      embedding
    rescue StandardError => e
      Rails.logger.error("Embedding generation failed: #{e.class} - #{e.message}")
      Rails.logger.error(e.backtrace.first(5).join("\n"))
      nil
    end

    def self.generate(text)
      new.generate_embedding(text)
    end
  end
end
