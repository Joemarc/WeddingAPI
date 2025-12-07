# frozen_string_literal: true

class SiteWizardService
  STEPS = [
    {
      name: "basics",
      fields: %i[partner1_name partner2_name wedding_date wedding_time],
      ai_enabled: false,
      required: true
    },
    {
      name: "template",
      fields: %i[template_id],
      ai_enabled: false,
      required: true
    },
    {
      name: "story",
      fields: %i[story],
      ai_enabled: true,
      generator: Ai::Generators::StoryGenerator
    },
    {
      name: "message",
      fields: %i[message],
      ai_enabled: true,
      generator: Ai::Generators::MessageGenerator
    },
    {
      name: "design",
      fields: %i[custom_colors custom_fonts],
      ai_enabled: true,
      generator: Ai::Generators::DesignGenerator
    },
    {
      name: "locations",
      fields: [],
      nested: :locations,
      ai_enabled: false
    },
    {
      name: "events",
      fields: [],
      nested: :events,
      ai_enabled: true,
      generator: Ai::Generators::DescriptionGenerator
    },
    {
      name: "accommodations",
      fields: [],
      nested: :accommodations,
      ai_enabled: true,
      generator: Ai::Generators::DescriptionGenerator
    },
    {
      name: "faqs",
      fields: [],
      nested: :faqs,
      ai_enabled: true,
      generator: Ai::Generators::FaqGenerator
    },
    {
      name: "review",
      fields: [],
      ai_enabled: false,
      required: false
    }
  ].freeze

  attr_reader :site

  def initialize(site)
    @site = site
  end

  def steps
    STEPS.map { |step| step_info(step) }
  end

  def current_step
    STEPS.each_with_index do |step, index|
      return step_info(step, index) unless step_completed?(step)
    end

    step_info(STEPS.last, STEPS.length - 1)
  end

  def step_by_name(name)
    step = STEPS.find { |s| s[:name] == name.to_s }
    return nil unless step

    step_info(step, STEPS.index(step))
  end

  def progress
    completed = STEPS.count { |step| step_completed?(step) }
    {
      completed: completed,
      total: STEPS.length,
      percentage: (completed.to_f / STEPS.length * 100).round
    }
  end

  def ai_suggestions_for_step(step_name, context = {})
    step = STEPS.find { |s| s[:name] == step_name.to_s }
    return nil unless step && step[:ai_enabled]

    generator = step[:generator]&.new(site: site)
    return nil unless generator

    generator.call(context: context)
  end

  def can_generate_ai?(step_name)
    step = STEPS.find { |s| s[:name] == step_name.to_s }
    step&.fetch(:ai_enabled, false)
  end

  private

  def step_info(step, index = nil)
    index ||= STEPS.index(step)

    {
      name: step[:name],
      index: index,
      fields: step[:fields],
      nested: step[:nested],
      ai_enabled: step[:ai_enabled],
      completed: step_completed?(step),
      required: step[:required] != false
    }
  end

  def step_completed?(step)
    return nested_completed?(step[:nested]) if step[:nested]
    return false if step[:required] == false && step[:fields].empty?

    step[:fields].all? do |field|
      value = site.send(field)
      value.present?
    end
  end

  def nested_completed?(nested_type)
    case nested_type
    when :locations
      site.locations.any?
    when :events
      site.events.any?
    when :accommodations
      true
    when :faqs
      true
    else
      true
    end
  end
end
