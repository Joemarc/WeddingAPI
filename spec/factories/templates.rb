# frozen_string_literal: true

FactoryBot.define do
  factory :template do
    name { Faker::Lorem.words(number: 2).join(" ").titleize }
    slug { name.parameterize }
    description { Faker::Lorem.paragraph }
    category { %w[elegant boheme moderne champetre minimaliste].sample }
    is_premium { false }
    default_colors { { primary: "#000000", secondary: "#FFFFFF" } }
    default_fonts { { heading: "Playfair Display", body: "Lato" } }

    trait :premium do
      is_premium { true }
    end
  end
end
