# frozen_string_literal: true

class SiteSerializer < ActiveModel::Serializer
  attributes :id, :slug, :custom_domain, :partner1_name, :partner2_name,
             :wedding_date, :wedding_time, :story, :message,
             :colors, :fonts, :is_published, :is_paid,
             :password_protected, :created_at, :updated_at

  belongs_to :template, serializer: TemplateSerializer
  has_many :locations, serializer: LocationSerializer
  has_many :events, serializer: EventSerializer

  def password_protected
    object.password_protected?
  end

  def wedding_date
    object.wedding_date&.iso8601
  end

  def created_at
    object.created_at.iso8601
  end

  def updated_at
    object.updated_at.iso8601
  end
end
