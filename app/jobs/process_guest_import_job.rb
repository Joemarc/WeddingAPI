# frozen_string_literal: true

class ProcessGuestImportJob < ApplicationJob
  queue_as :default

  def perform(site_id, file_path)
    site = Site.find_by(id: site_id)
    return unless site

    file = File.open(file_path)
    result = GuestImportService.new(site, file).call
    file.close

    # Clean up temp file
    File.delete(file_path) if File.exist?(file_path)

    # TODO: Notify user of import results
    Rails.logger.info "Guest import completed for site #{site_id}: #{result.imported_count} imported, #{result.skipped_count} skipped"
  end
end
