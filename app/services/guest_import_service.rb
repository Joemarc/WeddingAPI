# frozen_string_literal: true

require "csv"

class GuestImportService
  Result = Struct.new(:success?, :imported_count, :skipped_count, :errors, keyword_init: true)

  REQUIRED_HEADERS = %w[first_name last_name].freeze
  OPTIONAL_HEADERS = %w[email phone dietary_requirements notes plus_one_allowed plus_one_name group].freeze

  def initialize(site, file)
    @site = site
    @file = file
    @imported_count = 0
    @skipped_count = 0
    @errors = []
  end

  def call
    return Result.new(success?: false, errors: [ "No file provided" ]) unless @file.present?

    begin
      csv = CSV.parse(@file.read, headers: true, header_converters: :symbol)
      validate_headers!(csv.headers)

      csv.each_with_index do |row, index|
        import_row(row, index + 2) # +2 for 1-indexed and header row
      end

      Result.new(
        success?: @errors.empty?,
        imported_count: @imported_count,
        skipped_count: @skipped_count,
        errors: @errors
      )
    rescue CSV::MalformedCSVError => e
      Result.new(success?: false, errors: [ "Invalid CSV format: #{e.message}" ])
    end
  end

  private

  def validate_headers!(headers)
    missing = REQUIRED_HEADERS - headers.map(&:to_s)
    raise CSV::MalformedCSVError.new("Missing required headers: #{missing.join(', ')}", 1) if missing.any?
  end

  def import_row(row, line_number)
    guest_group = find_or_create_group(row[:group]) if row[:group].present?

    guest = @site.guests.build(
      first_name: row[:first_name]&.strip,
      last_name: row[:last_name]&.strip,
      email: row[:email]&.strip,
      phone: row[:phone]&.strip,
      dietary_requirements: row[:dietary_requirements]&.strip,
      notes: row[:notes]&.strip,
      plus_one_allowed: parse_boolean(row[:plus_one_allowed]),
      plus_one_name: row[:plus_one_name]&.strip,
      guest_group: guest_group
    )

    if guest.save
      @imported_count += 1
    else
      @skipped_count += 1
      @errors << "Line #{line_number}: #{guest.errors.full_messages.join(', ')}"
    end
  end

  def find_or_create_group(name)
    return nil if name.blank?
    @site.guest_groups.find_or_create_by!(name: name.strip)
  end

  def parse_boolean(value)
    return false if value.blank?
    %w[true yes 1 oui].include?(value.to_s.downcase.strip)
  end
end
