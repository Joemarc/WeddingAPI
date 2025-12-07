# frozen_string_literal: true

FactoryBot.define do
  factory :site do
    user
    template
    partner1_name { Faker::Name.first_name }
    partner2_name { Faker::Name.first_name }
    wedding_date { Faker::Date.forward(days: 180) }
    wedding_time { "15:00" }
    story { Faker::Lorem.paragraphs(number: 2).join("\n\n") }
    message { Faker::Lorem.paragraph }
    is_published { false }
    is_paid { false }

    trait :published do
      is_published { true }
      is_paid { true }
    end

    trait :paid do
      is_paid { true }
    end

    trait :with_password do
      password { "secret123" }
    end
  end
end
