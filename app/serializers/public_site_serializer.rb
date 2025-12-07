# frozen_string_literal: true

class PublicSiteSerializer < ActiveModel::Serializer
  attributes :id, :slug, :partner1_name, :partner2_name,
             :wedding_date, :wedding_time, :story, :message,
             :colors, :fonts

  has_many :locations, serializer: LocationSerializer
  has_many :events, serializer: EventSerializer
  has_many :gallery_images
  has_many :accommodations
  has_many :faqs
  has_one :cash_fund

  def wedding_date
    object.wedding_date&.iso8601
  end
end
