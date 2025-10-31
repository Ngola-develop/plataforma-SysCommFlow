module ApplicationHelper
  def flash_class(level)
    case level.to_s
    when 'notice' then 'alert-success'
    when 'success' then 'alert-success'  
    when 'error' then 'alert-danger'
    when 'alert' then 'alert-danger'
    when 'warning' then 'alert-warning'
    else 'alert-info'
    end
  end

  def current_user_full_name
    return 'Visitante' unless user_signed_in?
    current_user.full_name
  end

  def format_price(amount)
    return 'Grátis' if amount.zero?
    "R$ #{number_with_precision(amount, precision: 2, delimiter: '.', separator: ',')}"
  end

  def page_title(title = nil)
    base_title = "SysCommFlow - Soluções Tecnológicas"
    return base_title if title.blank?
    "#{title} | #{base_title}"
  end

  def store_status_badge(store)
    if store.active?
      content_tag :span, 'Ativa', class: 'badge bg-success'
    else
      content_tag :span, 'Inativa', class: 'badge bg-danger'
    end
  end
end
