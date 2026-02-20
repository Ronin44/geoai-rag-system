class KnowledgeChunk < ApplicationRecord
  belongs_to :location

  has_neighbors :embedding

  validates :content, presence: true
  validates :category, inclusion: { in: %w[general expert_tips geo_rules best_practices] }

  scope :similar_to, ->(embedding, limit: 5) {
    nearest_neighbors(:embedding, embedding, distance: "cosine").limit(limit)
  }

  scope :by_category, ->(category) { where(category: category) }
  scope :expert_tips, -> { where(category: 'expert_tips') }
  scope :geo_rules, -> { where(category: 'geo_rules') }
  scope :best_practices, -> { where(category: 'best_practices') }
end
