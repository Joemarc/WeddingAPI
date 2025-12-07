# frozen_string_literal: true

class TemplateSerializer < ActiveModel::Serializer
  attributes :id, :name, :slug, :description, :thumbnail_url,
             :category, :is_premium, :default_colors, :default_fonts
end
