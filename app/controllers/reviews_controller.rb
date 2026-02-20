class ReviewsController < ApplicationController
  before_action :set_location
  before_action :set_review, only: [:dispute, :generate_reply]

  def index
    @reviews = @location.reviews.recent.limit(20)
    @negative_count = @location.reviews.negative.count
    @positive_count = @location.reviews.positive.count
    @total_count = @location.reviews.count
    @avg_rating = @location.reviews.average(:rating)&.round(1) || 0
  end

  # POST /locations/:location_id/reviews/:id/dispute
  def dispute
    service = Ai::DisputeService.new(@review)
    result = service.generate_dispute

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "review_#{@review.id}_result",
          partial: 'reviews/dispute_result',
          locals: { result: result, review: @review }
        )
      end
      format.json { render json: result }
      format.html { redirect_to location_reviews_path(@location), notice: result[:success] ? 'Жалоба сгенерирована' : result[:error] }
    end
  end

  # POST /locations/:location_id/reviews/:id/generate_reply
  def generate_reply
    service = Ai::ReplyService.new(@review)
    result = service.generate_reply

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "review_#{@review.id}_result",
          partial: 'reviews/reply_result',
          locals: { result: result, review: @review }
        )
      end
      format.json { render json: result }
      format.html { redirect_to location_reviews_path(@location), notice: result[:success] ? 'Ответ сгенерирован' : result[:error] }
    end
  end

  # POST /locations/:location_id/reviews/seed
  def seed
    # Generate sample reviews for testing
    sample_reviews = [
      { author: 'Иван Петров', rating: 1, content: 'Ужасный сервис! Ждал 2 часа, никто не подошел. Никому не рекомендую!', platform: 'Яндекс' },
      { author: 'Мария Сидорова', rating: 2, content: 'Цены завышены, качество низкое. Разочарована.', platform: 'Яндекс' },
      { author: 'Алексей К.', rating: 5, content: 'Отличное место! Всё понравилось, обязательно вернусь.', platform: 'Google' },
      { author: 'Ольга В.', rating: 4, content: 'Хороший сервис, но можно было бы и быстрее.', platform: 'Яндекс' },
      { author: 'Дмитрий Н.', rating: 1, content: 'Обман! Оплатил услугу, а её не оказали. Требую возврат!', platform: '2ГИС' },
      { author: 'Елена М.', rating: 5, content: 'Прекрасное обслуживание, внимательный персонал.', platform: 'Яндекс' },
      { author: 'Сергей П.', rating: 3, content: 'Нормально, но ничего особенного.', platform: 'Google' },
      { author: 'Анна К.', rating: 2, content: 'Грязно, шумно, персонал грубый. Не советую.', platform: 'Яндекс' }
    ]

    sample_reviews.each do |review_data|
      @location.reviews.create!(
        author_name: review_data[:author],
        rating: review_data[:rating],
        content: review_data[:content],
        platform: review_data[:platform],
        published_at: rand(1..30).days.ago
      )
    end

    redirect_to location_reviews_path(@location), notice: 'Тестовые отзывы добавлены'
  end

  private

  def set_location
    @location = Location.find(params[:location_id])
  end

  def set_review
    @review = @location.reviews.find(params[:id])
  end
end
