# frozen_string_literal: true

FactoryBot.define do
  factory :guest do
    site
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    email { Faker::Internet.unique.email }
    phone { Faker::PhoneNumber.phone_number }
    rsvp_status { :pending }
    plus_one_allowed { false }

    trait :confirmed do
      rsvp_status { :confirmed }
      rsvp_at { Time.current }
    end

    trait :declined do
      rsvp_status { :declined }
      rsvp_at { Time.current }
    end

    trait :with_plus_one do
      plus_one_allowed { true }
      plus_one_name { Faker::Name.name }
    end

    trait :with_dietary_requirements do
      dietary_requirements { %w[vegetarian vegan gluten-free].sample }
    end
  end
end
