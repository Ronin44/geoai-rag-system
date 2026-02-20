module Ai
  class ReplyService
    def initialize(review)
      @review = review
      @client = OpenAI::Client.new
      @embeddings_service = EmbeddingsService.new
    end

    # Generate professional reply to review
    # @return [Hash] { success: Boolean, reply_text: String, strategy: String }
    def generate_reply
      # Find relevant expert tips for reply strategy
      expert_tips = find_reply_tips
      
      # Generate reply based on sentiment and tips
      reply_text = generate_reply_text(expert_tips)
      
      {
        success: true,
        reply_text: reply_text,
        strategy: determine_strategy,
        tips_used: expert_tips.size
      }
    rescue => e
      Rails.logger.error("Reply generation failed: #{e.message}")
      error_response(e.message)
    end

    private

    def find_reply_tips
      # Search for relevant reply strategies
      query = case @review.sentiment
              when 'negative' then 'ответ на негативный отзыв клиента'
              when 'positive' then 'ответ на положительный отзыв клиента'
              else 'ответ на отзыв клиента'
              end

      query_embedding = @embeddings_service.generate_embedding(query)
      return [] unless query_embedding

      KnowledgeChunk
        .expert_tips
        .nearest_neighbors(:embedding, query_embedding, distance: "cosine")
        .limit(3)
    end

    def generate_reply_text(expert_tips)
      prompt = build_reply_prompt(expert_tips)
      
      response = @client.chat(
        parameters: {
          model: "gpt-4o-mini",
          messages: [
            { role: "system", content: system_prompt },
            { role: "user", content: prompt }
          ],
          temperature: 0.7
        }
      )

      response.dig("choices", 0, "message", "content") || fallback_reply_text
    end

    def system_prompt
      <<~PROMPT
        Ты - профессиональный менеджер по работе с клиентами.
        Твоя задача - составить вежливый, профессиональный ответ на отзыв клиента.
        
        Требования к ответу:
        1. Вежливый и профессиональный тон
        2. Персонализация (обращение по имени если есть)
        3. Адекватная реакция на содержание отзыва
        4. Для негативных отзывов - извинения и предложение решения
        5. Для положительных - благодарность и приглашение вернуться
        6. Длина 100-200 слов
        7. Подпись с названием организации
      PROMPT
    end

    def build_reply_prompt(expert_tips)
      <<~PROMPT
        Составь ответ на следующий отзыв:
        
        Автор: #{@review.author_name}
        Рейтинг: #{@review.rating}/5
        Тональность: #{@review.sentiment}
        Текст отзыва: "#{@review.content}"
        
        Организация: #{@review.location.name}
        
        Экспертные рекомендации по ответу:
        #{expert_tips.map { |t| "- #{t.content.truncate(150)}" }.join("\n")}
        
        Составь профессиональный ответ, используя рекомендации.
      PROMPT
    end

    def determine_strategy
      case @review.sentiment
      when 'negative'
        'apology_and_solution'
      when 'positive'
        'gratitude_and_invitation'
      else
        'neutral_acknowledgment'
      end
    end

    def fallback_reply_text
      case @review.sentiment
      when 'negative'
        <<~TEXT
          Уважаемый #{@review.author_name}!

          Благодарим за обратную связь. Приносим извинения за доставленные неудобства.
          Мы обязательно разберёмся в ситуации и примем меры для её устранения.

          С уважением,
          Команда #{@review.location.name}
        TEXT
      when 'positive'
        <<~TEXT
          #{@review.author_name}, спасибо за тёплые слова!

          Мы рады, что вам понравилось. Будем рады видеть вас снова!

          С уважением,
          Команда #{@review.location.name}
        TEXT
      else
        <<~TEXT
          #{@review.author_name}, благодарим за отзыв!

          Ваше мнение важно для нас. Мы постоянно работаем над улучшением качества сервиса.

          С уважением,
          Команда #{@review.location.name}
        TEXT
      end
    end

    def error_response(message)
      {
        success: false,
        error: message,
        reply_text: fallback_reply_text,
        strategy: 'fallback'
      }
    end
  end
end
