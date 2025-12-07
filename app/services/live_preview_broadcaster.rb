# frozen_string_literal: true

class LivePreviewBroadcaster
  attr_reader :site

  def initialize(site)
    @site = site
  end

  def ai_typing(field = nil)
    broadcast({
      type: "ai_typing",
      field: field,
      cursor: true
    })
  end

  def ai_chunk(content, field)
    broadcast({
      type: "ai_chunk",
      content: content,
      field: field,
      timestamp: Time.current.to_f
    })
  end

  def field_complete(field, value)
    broadcast({
      type: "field_complete",
      field: field,
      value: value
    })
  end

  def ai_complete
    broadcast({ type: "ai_complete" })
  end

  def design_update(colors:, fonts:)
    broadcast({
      type: "design_update",
      colors: colors,
      fonts: fonts
    })
  end

  def ai_error(message)
    broadcast({
      type: "ai_error",
      message: message
    })
  end

  private

  def broadcast(data)
    LivePreviewChannel.broadcast_to(site, data)
  end
end
