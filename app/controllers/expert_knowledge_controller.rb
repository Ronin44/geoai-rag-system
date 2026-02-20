class ExpertKnowledgeController < ApplicationController
  def index
    @chunks = KnowledgeChunk
      .includes(:location)
      .order(created_at: :desc)
      .limit(50)
    
    @categories = %w[expert_tips geo_rules best_practices general]
    @category_counts = KnowledgeChunk.group(:category).count
  end

  def new
    @locations = Location.all
    @categories = %w[expert_tips geo_rules best_practices]
  end

  def create
    location = Location.find(params[:location_id])
    
    service = Ai::IngestionService.new
    chunks = service.ingest(
      text: params[:content],
      location: location,
      category: params[:category],
      source: params[:source],
      skip_embeddings: params[:skip_embeddings] == '1'
    )

    notice = "Successfully added #{chunks.size} knowledge chunks"
    notice += " (embeddings will be generated later)" if params[:skip_embeddings] == '1'

    redirect_to expert_knowledge_index_path, notice: notice
  rescue => e
    redirect_to expert_knowledge_index_path, alert: "Error: #{e.message}"
  end

  def by_category
    @category = params[:category]
    @chunks = KnowledgeChunk
      .by_category(@category)
      .includes(:location)
      .order(created_at: :desc)
  end
end
