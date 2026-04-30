module Pageable
  extend ActiveSupport::Concern
  include Pagy::Backend

  # Paginates collection, sets @pagy, and returns the page records.
  def paginate(collection)
    @pagy, records = pagy(collection, limit: per_page)
    records
  end

  private

  def per_page
    [ params.fetch(:per_page, 25).to_i, 100 ].min
  end
end
