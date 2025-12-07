# frozen_string_literal: true

class SiteGenerationChannel < ApplicationCable::Channel
  def subscribed
    @site = Site.find(params[:site_id])
    authorize_site!
    stream_for @site
  end

  def unsubscribed
    stop_all_streams
  end

  def generate(data)
    GenerateContentJob.perform_later(
      site_id: @site.id,
      user_id: current_user.id,
      generation_type: data["type"],
      context: data["context"]&.to_h || {},
      stream: data["stream"] != false
    )
  end

  def refine(data)
    RefineContentJob.perform_later(
      site_id: @site.id,
      user_id: current_user.id,
      field: data["field"],
      current_content: data["current_content"],
      instructions: data["instructions"]
    )
  end

  private

  def authorize_site!
    unless @site.user_id == current_user.id
      reject
    end
  end
end
