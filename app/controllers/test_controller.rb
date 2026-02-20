class TestController < ApplicationController
  def ai_test
    result = {
      api_key_present: ENV['OPENAI_API_KEY'].present?,
      api_key_length: ENV['OPENAI_API_KEY']&.length,
      api_base: OpenAI.configuration.uri_base,
      embedding: nil,
      error: nil,
      response_debug: nil
    }
    
    begin
      # Test direct API call
      client = OpenAI::Client.new
      api_response = client.embeddings(
        parameters: {
          model: "text-embedding-3-small",
          input: "Тестовая фраза для вектора"
        }
      )
      
      result[:response_debug] = api_response.inspect
      
      # Try to extract embedding
      embedding = api_response.dig("data", 0, "embedding") || 
                  api_response.dig(:data, 0, :embedding)
      
      if embedding
        result[:embedding] = {
          size: embedding.size,
          first_3: embedding.first(3),
          last_3: embedding.last(3)
        }
        
        # Create test location and knowledge chunk
        location = Location.first_or_create!(
          name: 'Test Location',
          latitude: 55.7558,
          longitude: 37.6173
        )
        
        chunk = KnowledgeChunk.create!(
          content: 'Тестовая фраза для вектора',
          embedding: embedding,
          location: location,
          source: 'test'
        )
        
        result[:location_id] = location.id
        result[:chunk_id] = chunk.id
      else
        result[:error] = "Embedding not found in response"
      end
    rescue => e
      result[:error] = "#{e.class}: #{e.message}"
      result[:backtrace] = e.backtrace.first(3)
    end
    
    render json: result
  end
end
