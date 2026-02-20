class Review < ApplicationRecord
  belongs_to :location

  validates :author_name, presence: true
  validates :content, presence: true
  validates :rating, presence: true, inclusion: { in: 1..5 }
  validates :sentiment, inclusion: { in: %w[positive negative neutral] }

  scope :recent, -> { order(published_at: :desc, created_at: :desc) }
  scope :negative, -> { where(sentiment: 'negative') }
  scope :positive, -> { where(sentiment: 'positive') }
  scope :neutral, -> { where(sentiment: 'neutral') }
  scope :low_rated, -> { where('rating <= ?', 2) }

  # Automatically determine sentiment based on rating
  before_validation :set_sentiment, if: -> { sentiment.nil? && rating.present? }

  def negative?
    sentiment == 'negative' || rating <= 2
  end

  def positive?
    sentiment == 'positive' || rating >= 4
  end

  def stars_html
    full = rating
    empty = 5 - rating
    ('★' * full) + ('☆' * empty)
  end

  private

  def set_sentiment
    self.sentiment = case rating
                     when 1..2 then 'negative'
                     when 4..5 then 'positive'
                     else 'neutral'
                     end
  end
end
