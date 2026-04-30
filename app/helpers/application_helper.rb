module ApplicationHelper
  include Pagy::Frontend

  # Renders a sortable column header link.
  # Preserves all current filter/pagination params and toggles sort direction.
  def sort_link(label, column)
    current_sort = params[:sort].to_s
    current_dir  = params[:dir] || "desc"
    is_active    = current_sort == column.to_s

    new_dir = (is_active && current_dir == "asc") ? "desc" : "asc"
    icon    = is_active ? (current_dir == "asc" ? " ↑" : " ↓") : " ↕"

    new_params = request.query_parameters
      .except("sort", "dir", "page")
      .merge("sort" => column.to_s, "dir" => new_dir)

    link_to "#{label}#{icon}".html_safe,
            "#{request.path}?#{new_params.to_query}",
            class: "sort-link #{"sort-active" if is_active}"
  end

  # Renders prev/next pagination nav using @pagy set by the controller.
  def pagy_simple_nav(pagy, url_params: {})
    return "" unless pagy && pagy.pages > 1

    base_params = request.query_parameters.except("page").merge(url_params.stringify_keys)

    prev_url = pagy.prev ? "#{request.path}?#{base_params.merge("page" => pagy.prev).to_query}" : nil
    next_url = pagy.next ? "#{request.path}?#{base_params.merge("page" => pagy.next).to_query}" : nil

    content_tag :nav, class: "pagination" do
      concat(link_to("← Anterior", prev_url, class: "page-link #{"disabled" unless prev_url}")) if prev_url
      concat(link_to("← Anterior", "#", class: "page-link disabled")) unless prev_url

      concat content_tag(:span, "Página #{pagy.page} de #{pagy.pages}  (#{pagy.count} registros)", class: "page-info")

      concat(link_to("Próxima →", next_url, class: "page-link")) if next_url
      concat(link_to("Próxima →", "#", class: "page-link disabled")) unless next_url
    end
  end
end
