module Ai
  class AnalystService
    def initialize(audit_report)
      @report = audit_report
      @location = audit_report.location
      @client = OpenAI::Client.new
    end

    # Analyze audit report and generate recommendations
    # @return [Hash] structured recommendations
    def analyze
      audit_data = @report.checks
      
      # Search for relevant expert tips
      relevant_tips = find_relevant_tips(audit_data)
      
      # Generate AI analysis
      prompt = build_analysis_prompt(audit_data, relevant_tips)
      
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

      content = response.dig("choices", 0, "message", "content")
      parse_recommendations(content)
    rescue => e
      Rails.logger.error("AI Analysis failed: #{e.message}")
      fallback_recommendations(audit_data)
    end

    private

    def system_prompt
      <<~PROMPT
        You are an expert in local SEO and geo-marketing. 
        Analyze the audit data and provide structured recommendations.
        
        Respond in JSON format with the following structure:
        {
          "issues": [
            {
              "what": "What needs to be fixed",
              "why": "Why it's important",
              "priority": "high/medium/low",
              "category": "description/photos/reviews/engagement"
            }
          ],
          "strengths": ["List of what's done well"],
          "quick_wins": ["Easy improvements with high impact"]
        }
      PROMPT
    end

    def build_analysis_prompt(audit_data, tips)
      <<~PROMPT
        Analyze this location audit:
        
        Current Score: #{@report.score}/100
        
        Audit Data:
        #{audit_data.to_json}
        
        Relevant Expert Tips from Knowledge Base:
        #{tips.map(&:content).join("\n---\n")}
        
        Provide specific, actionable recommendations based on the audit data and expert tips.
      PROMPT
    end

    def find_relevant_tips(audit_data)
      # Create embedding for audit context
      context = "Location audit: #{audit_data.to_json}"
      embedding = Ai::EmbeddingsService.generate(context)
      
      return [] unless embedding

      # Search for similar expert tips
      KnowledgeChunk
        .expert_tips
        .similar_to(embedding, limit: 3)
    end

    def parse_recommendations(content)
      # Try to parse JSON response
      JSON.parse(content)
    rescue JSON::ParserError
      # Fallback to text parsing
      {
        "issues" => [{ "what" => content, "why" => "AI generated", "priority" => "medium" }],
        "strengths" => [],
        "quick_wins" => []
      }
    end

    def fallback_recommendations(audit_data)
      issues = []
      
      unless audit_data[:has_description]
        issues << {
          "what" => "Add a detailed business description",
          "why" => "Descriptions help customers understand your business and improve SEO",
          "priority" => "high",
          "category" => "description"
        }
      end
      
      if audit_data[:photos_count].to_i < 5
        issues << {
          "what" => "Add more photos (#{5 - audit_data[:photos_count].to_i} needed)",
          "why" => "Locations with 5+ photos get 42% more requests",
          "priority" => "high",
          "category" => "photos"
        }
      end
      
      if audit_data[:last_reply_days_ago].to_i > 7
        issues << {
          "what" => "Reply to recent reviews",
          "why" => "Active engagement improves customer trust and ranking",
          "priority" => "medium",
          "category" => "engagement"
        }
      end
      
      {
        "issues" => issues,
        "strengths" => audit_data.select { |_, v| v == true }.keys.map(&:to_s),
        "quick_wins" => ["Add business hours", "Verify phone number"]
      }
    end
  end
end
