module Sortable
  extend ActiveSupport::Concern

  def apply_order(collection, default_col: "created_at", default_dir: "desc")
    col, dir = extract_sort_params(default_col, default_dir)

    if sort_by_association?
      association_name, assoc_col = params[:sort].split(".")
      join_and_sort(collection, association_name, assoc_col, dir)
    else
      model = current_model(collection)
      # Fallback to default if column doesn't exist (prevents SQL injection)
      col = default_col unless model.column_names.include?(col)
      collection.order("#{model.table_name}.#{col} #{dir}")
    end
  end

  private

  def extract_sort_params(default_col, default_dir)
    col = params[:sort].presence || default_col
    dir = params[:dir] == "asc" ? "asc" : "desc"
    [ col, dir ]
  end

  def sort_by_association?
    params[:sort].to_s.include?(".")
  end

  def join_and_sort(collection, association_name, col, dir)
    model       = current_model(collection)
    association = model.reflect_on_association(association_name.to_sym)
    return collection if association.nil?

    associated_table = association.klass.table_name
    return collection unless association.klass.column_names.include?(col)

    collection
      .joins(association_name.to_sym)
      .order("#{associated_table}.#{col} #{dir}")
      .distinct
  end

  def current_model(collection)
    collection.klass
  end
end
