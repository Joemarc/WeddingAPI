# frozen_string_literal: true

class LivePreviewChannel < ApplicationCable::Channel
  def subscribed
    @site = Site.find(params[:site_id])
    authorize_site!
    stream_for @site

    broadcast_site_state
  end

  def unsubscribed
    stop_all_streams
  end

  def prompt(data)
    AiChatJob.perform_later(
      site_id: @site.id,
      user_id: current_user.id,
      message: data["message"],
      target_field: data["field"]
    )

    broadcast_ai_status("thinking")
  end

  def update_field(data)
    field = data["field"]
    value = data["value"]

    if @site.respond_to?("#{field}=")
      @site.update!(field => value)
      broadcast_field_update(field, value)
    end
  end

  private

  def authorize_site!
    unless @site.user_id == current_user.id
      reject
    end
  end

  def broadcast_site_state
    LivePreviewChannel.broadcast_to(@site, {
      type: "site_state",
      site: site_data
    })
  end

  def broadcast_field_update(field, value)
    LivePreviewChannel.broadcast_to(@site, {
      type: "field_update",
      field: field,
      value: value
    })
  end

  def broadcast_ai_status(status)
    LivePreviewChannel.broadcast_to(@site, {
      type: "ai_status",
      status: status
    })
  end

  def site_data
    {
      id: @site.id,
      slug: @site.slug,
      partner1_name: @site.partner1_name,
      partner2_name: @site.partner2_name,
      wedding_date: @site.wedding_date,
      wedding_time: @site.wedding_time,
      story: @site.story,
      message: @site.message,
      custom_colors: @site.custom_colors,
      custom_fonts: @site.custom_fonts,
      template: {
        id: @site.template&.id,
        name: @site.template&.name,
        category: @site.template&.category
      }
    }
  end
end
