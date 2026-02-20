class AuditReport < ApplicationRecord
  belongs_to :location

  validates :score, presence: true, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }
  validates :checks, presence: true

  scope :recent, -> { order(created_at: :desc) }
  scope :by_score, -> { order(score: :desc) }

  def self.generate_for_location(location, audit_data)
    create!(
      location: location,
      score: calculate_score(audit_data),
      checks: audit_data,
      recommendations: nil # Will be filled by AI analyst
    )
  end

  def self.calculate_score(data)
    score = 0
    score += 20 if data[:has_description]
    score += [data[:photos_count].to_i * 10, 30].min
    score += 20 if data[:has_reviews]
    score += 20 if data[:last_reply_days_ago].to_i < 7
    score += 10 if data[:has_website]
    [score, 100].min
  end
end
