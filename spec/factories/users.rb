# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    email { Faker::Internet.unique.email }
    password { "password123" }
    password_confirmation { "password123" }
    name { Faker::Name.name }
    role { :couple }

    trait :wedding_planner do
      role { :wedding_planner }
    end

    trait :admin do
      role { :admin }
    end
  end
end
