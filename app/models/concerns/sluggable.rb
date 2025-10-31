module Sluggable
  extend ActiveSupport::Concern
  
  included do
    extend FriendlyId
    friendly_id :name, use: :slugged
  end

  def should_generate_new_friendly_id?
    name_changed? || slug.blank?
  end
end
