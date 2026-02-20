module Ai
  class DisputeService
    def initialize(review)
      @review = review
      @client = OpenAI::Client.new
      @embeddings_service = EmbeddingsService.new
    end

    # Generate dispute text for negative review
    # @return [Hash] { success: Boolean, dispute_text: String, violations: Array }
    def generate_dispute
      return error_response("Review is not negative") unless @review.negative?

      # Find violations in geo_rules
      violations = find_violations
      
      # Find expert tips for argumentation
      expert_tips = find_expert_tips
      
      # Generate dispute text using AI
      dispute_text = generate_dispute_text(violations, expert_tips)
      
      {
        success: true,
        dispute_text: dispute_text,
        violations: violations.map { |chunk| { rule: chunk.content, source: chunk.source } },
        tips_used: expert_tips.size
      }
    rescue => e
      Rails.logger.error("Dispute generation failed: #{e.message}")
      Rails.logger.error(e.backtrace.first(5).join("\n"))
      error_response(e.message)
    end

    private

    def find_violations
      # Generate embedding for review content
      review_embedding = @embeddings_service.generate_embedding(@review.content)
      return [] unless review_embedding

      # Search for relevant rules in geo_rules category
      KnowledgeChunk
        .geo_rules
        .nearest_neighbors(:embedding, review_embedding, distance: "cosine")
        .limit(5)
    end

    def find_expert_tips
      # Search for expert tips on disputing reviews
      query = "аргументы для оспаривания негативного отзыва"
      query_embedding = @embeddings_service.generate_embedding(query)
      return [] unless query_embedding

      KnowledgeChunk
        .expert_tips
        .nearest_neighbors(:embedding, query_embedding, distance: "cosine")
        .limit(3)
    end

    def generate_dispute_text(violations, expert_tips)
      prompt = build_dispute_prompt(violations, expert_tips)
      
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

      response.dig("choices", 0, "message", "content") || fallback_dispute_text(violations)
    end

    def system_prompt
      <<~PROMPT
        Ты - юридический эксперт по модерации контента на платформах отзывов.
        Твоя задача - составить официальную жалобу в службу поддержки платформы.
        
        Требования к жалобе:
        1. Официальный деловой тон
        2. Чёткая структура с обоснованиями
        3. Цитаты правил платформы
        4. Конкретные доказательства нарушений
        5. Требование об удалении отзыва
        
        Формат ответа:
        - Обращение
        - Описание проблемы с цитатами правил
        - Перечисление нарушений с доказательствами
        - Требование и заключение
      PROMPT
    end

    def build_dispute_prompt(violations, expert_tips)
      <<~PROMPT
        Составь официальную жалобу на следующий отзыв:
        
        Автор: #{@review.author_name}
        Рейтинг: #{@review.rating}/5
        Текст отзыва: "#{@review.content}"
        Платформа: #{@review.platform || 'Яндекс'}
        
        Найденные нарушения правил платформы:
        #{violations.map.with_index { |v, i| "#{i + 1}. #{v.content.truncate(200)}" }.join("\n")}
        
        Экспертные рекомендации по аргументации:
        #{expert_tips.map { |t| "- #{t.content.truncate(150)}" }.join("\n")}
        
        Составь жалобу, основываясь на найденных правилах и рекомендациях.
      PROMPT
    end

    def fallback_dispute_text(violations)
      <<~TEXT
        Уважаемая служба поддержки #{@review.platform || 'Яндекс'}!

        Обращаюсь с жалобой на отзыв пользователя "#{@review.author_name}" (рейтинг: #{@review.rating}/5).

        На основании правил модерации платформы данный отзыв содержит следующие нарушения:

        #{violations.map.with_index { |v, i| "#{i + 1}. #{v.content.truncate(300)}" }.join("\n\n")}

        Прошу рассмотреть данную жалобу и удалить отзыв в соответствии с правилами модерации.

        С уважением,
        Представитель организации "#{@review.location.name}"
      TEXT
    end

    def error_response(message)
      {
        success: false,
        error: message,
        dispute_text: nil,
        violations: []
      }
    end
  end
end
