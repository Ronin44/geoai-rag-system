module Geo
  class AuditService
    # Mock data structure for location audit
    MOCK_CHECKS = {
      has_description: true,
      photos_count: 5,
      has_reviews: true,
      last_reply_days_ago: 20,
      has_website: true,
      has_phone: true,
      has_hours: true,
      has_category: true,
      rating: 4.5,
      review_count: 42
    }.freeze

    def initialize(location)
      @location = location
    end

    # Run audit (currently mocked, will use Playwright in future)
    # @return [Hash] audit data
    def run_audit
      # TODO: Replace with actual Playwright scraping
      # For now, return mock data with some randomization
      
      mock_data = MOCK_CHECKS.dup
      mock_data[:photos_count] = rand(0..10)
      mock_data[:last_reply_days_ago] = rand(1..60)
      mock_data[:rating] = (rand(30..50) / 10.0).round(1)
      mock_data[:review_count] = rand(0..100)
      
      # Randomize boolean flags for variety
      mock_data[:has_description] = [true, true, true, false].sample
      mock_data[:has_reviews] = mock_data[:review_count] > 0
      mock_data[:has_website] = [true, true, false].sample
      mock_data[:has_phone] = [true, true, true, false].sample
      
      mock_data
    end

    # Create audit report from audit data
    # @param audit_data [Hash] data from run_audit
    # @return [AuditReport]
    def create_report(audit_data = nil)
      audit_data ||= run_audit
      
      AuditReport.generate_for_location(@location, audit_data)
    end

    # Run full audit with AI analysis
    # @return [AuditReport]
    def run_full_audit
      audit_data = run_audit
      report = create_report(audit_data)
      
      # Generate AI recommendations
      analyst = Ai::AnalystService.new(report)
      recommendations = analyst.analyze
      
      report.update!(recommendations: recommendations)
      report
    end

    class << self
      # Quick audit without saving
      def quick_audit(location)
        new(location).run_audit
      end

      # Full audit with report creation
      def audit_location(location)
        new(location).run_full_audit
      end
    end
  end
end
