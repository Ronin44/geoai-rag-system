class Location < ApplicationRecord
  has_many :knowledge_chunks, dependent: :destroy
  has_many :audit_reports, dependent: :destroy
  has_many :reviews, dependent: :destroy

  validates :name, presence: true
  validates :latitude, presence: true, numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }
  validates :longitude, presence: true, numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }

  def latest_audit
    audit_reports.recent.first
  end

  def negative_reviews
    reviews.negative.recent
  end
end
