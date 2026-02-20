class AuditsController < ApplicationController
  def index
    @audits = AuditReport
      .includes(:location)
      .recent
      .limit(20)
  end

  def show
    @audit = AuditReport.find(params[:id])
    @recommendations = @audit.recommendations || {}
    
    # Load expert tips that were used for recommendations
    @expert_tips_used = load_expert_tips_for_audit(@audit) if @recommendations.present?
  end

  def new
    @locations = Location.all
  end

  def create
    location = Location.find(params[:location_id])
    
    # Run audit
    report = Geo::AuditService.audit_location(location)
    
    # Generate AI recommendations using Expert Tips
    analyst = Ai::AnalystService.new(location, report.checks)
    recommendations = analyst.analyze
    
    # Update report with AI recommendations
    report.update!(recommendations: recommendations) if recommendations.present?
    
    redirect_to audit_path(report), 
      notice: "Аудит завершён! Оценка: #{report.score}/100"
  rescue => e
    Rails.logger.error("Audit failed: #{e.message}")
    Rails.logger.error(e.backtrace.first(5).join("\n"))
    redirect_to audits_path, 
      alert: "Ошибка аудита: #{e.message}"
  end

  def run_quick
    location = Location.find(params[:location_id])
    audit_data = Geo::AuditService.quick_audit(location)
    
    render json: {
      location: location.name,
      score: AuditReport.calculate_score(audit_data),
      checks: audit_data
    }
  end

  private

  def load_expert_tips_for_audit(audit)
    # Find expert tips relevant to this audit's issues
    return [] unless audit.checks.present?
    
    # Search for tips related to audit issues
    query_terms = audit.checks.select { |_, v| v == false || v == 0 }.keys.join(' ')
    return [] if query_terms.blank?
    
    begin
      embeddings_service = Ai::EmbeddingsService.new
      query_embedding = embeddings_service.generate_embedding("#{query_terms} улучшение карточки")
      
      KnowledgeChunk
        .expert_tips
        .nearest_neighbors(:embedding, query_embedding, distance: "cosine")
        .limit(3)
    rescue => e
      Rails.logger.error("Failed to load expert tips: #{e.message}")
      []
    end
  end
end
