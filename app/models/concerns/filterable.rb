module Filterable
  extend ActiveSupport::Concern

  included do
    scope :filter_by, ->(params) { apply_filters(params) }
  end

  class_methods do
    def apply_filters(params)
      return all if params.blank?

      params.reduce(all) do |query, (field, value)|
        field = field.to_s
        next query if value.blank? && !value.is_a?(Hash)

        if association_filter?(field)
          apply_association_filter(query, field, value)
        else
          apply_single_filter(query, field, value)
        end
      end
    end

    private

    def association_filter?(field)
      reflect_on_association(field.to_sym).present?
    end

    def apply_association_filter(query, association_name, sub_params)
      return query unless sub_params.is_a?(Hash)

      association = reflect_on_association(association_name.to_sym)
      return query if association.nil?

      associated_model = association.klass
      associated_table = associated_model.table_name

      conditions = build_association_conditions(associated_model, associated_table, sub_params)
      return query if conditions.nil?

      query.joins(association_name.to_sym).where(conditions).distinct
    end

    def build_association_conditions(model, table, sub_params)
      result = sub_params.reduce(model.all) do |q, (field, value)|
        field = field.to_s
        apply_single_filter(q, field, value, table_override: table)
      end

      result.where_clause.ast
    rescue StandardError
      nil
    end

    def apply_single_filter(query, field, value, table_override: nil)
      table = table_override || table_name
      model = model_for_table(table)
      return query if model.nil?
      return query unless model.column_names.include?(base_field(field))

      case value
      when Hash  then apply_hash_filter(query, field, value, table)
      when Array then query.where("#{table}.#{field}" => value)
      else            apply_scalar_filter(query, field, value, table)
      end
    end

    def apply_scalar_filter(query, field, value, table)
      col = "#{table}.#{field}"

      if date_like?(value)
        parsed = parse_date(value)
        return parsed ? query.where(col => parsed.all_day) : query
      end

      if value.is_a?(String)
        model    = model_for_table(table)
        col_type = model&.columns_hash&.dig(field)&.type
        # ILIKE only for text/string columns — integers/decimals use exact match
        return query.where("#{col} ILIKE ?", "%#{value}%") if col_type.nil? || [:string, :text].include?(col_type)
      end

      query.where(col => value)
    end

    def apply_hash_filter(query, field, value, table)
      col = "#{table}.#{field}"

      value.reduce(query) do |q, (operator, v)|
        next q if v.blank?

        v = cast_value(v, field, table)

        case operator.to_sym
        when :eq       then q.where("#{col} = ?", v)
        when :neq      then q.where("#{col} != ?", v)
        when :gt       then q.where("#{col} > ?", v)
        when :gte      then q.where("#{col} >= ?", v)
        when :lt       then q.where("#{col} < ?", v)
        when :lte      then q.where("#{col} <= ?", v)
        when :like     then q.where("#{col} ILIKE ?", "%#{v}%")
        when :not_null then q.where.not(field => nil)
        when :null     then q.where(field => nil)
        else q
        end
      end
    end

    def cast_value(value, field, table)
      return value unless value.is_a?(String) && date_like?(value)

      model    = model_for_table(table)
      col_type = model&.columns_hash&.dig(field)&.type

      return parse_date(value)&.beginning_of_day if col_type == :datetime
      return parse_date(value)                   if col_type == :date

      value
    end

    def date_like?(value)
      value.is_a?(String) && value.match?(/\A\d{4}-\d{2}-\d{2}/)
    end

    def parse_date(value)
      Date.parse(value)
    rescue ArgumentError, TypeError
      nil
    end

    def base_field(field)
      field.delete_suffix("_from").delete_suffix("_to")
    end

    def model_for_table(table_name)
      return self if self.table_name == table_name

      ActiveRecord::Base.descendants.find { |m| m.table_name == table_name }
    end
  end
end
