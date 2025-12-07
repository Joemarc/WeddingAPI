# frozen_string_literal: true

module Ai
  class Broadcaster
    attr_reader :site

    def initialize(site)
      @site = site
    end

    def progress(message, percentage)
      broadcast({
        type: "progress",
        message: message,
        percentage: percentage
      })
    end

    def chunk(content, field)
      broadcast({
        type: "chunk",
        content: content,
        field: field,
        timestamp: Time.current.to_f
      })
    end

    def complete(result, field = nil)
      broadcast({
        type: "complete",
        result: result,
        field: field
      })
    end

    def error(message)
      broadcast({
        type: "error",
        message: message
      })
    end

    private

    def broadcast(data)
      SiteGenerationChannel.broadcast_to(site, data)
    end
  end
end
