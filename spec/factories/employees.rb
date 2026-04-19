FactoryBot.define do
  factory :employee do
    first_name        { Faker::Name.first_name }
    last_name         { Faker::Name.last_name }
    sequence(:email)  { |n| "emp#{n}@example.com" }
    job_title         { 'Software Engineer' }
    department        { 'Engineering' }
    country           { 'United States' }
    salary            { rand(50_000.0..150_000.0).round(2) }
    currency          { 'USD' }
    hire_date         { Date.today - rand(365) }
    employment_status { :active }
  end
end
