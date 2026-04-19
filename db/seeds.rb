# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
require 'faker'

COUNTRIES_WITH_CURRENCY = {
  'United States' => 'USD', 'United Kingdom' => 'GBP', 'India' => 'INR',
  'Germany' => 'EUR', 'Canada' => 'CAD', 'Australia' => 'AUD',
  'France' => 'EUR', 'Japan' => 'JPY', 'Brazil' => 'BRL',
  'Netherlands' => 'EUR'
}.freeze

TOTAL        = 10_000
BATCH_SIZE   = 2_000
puts "Clearing existing employees..."
Employee.delete_all


puts "Generating #{TOTAL} employees..."

records = Array.new(TOTAL) do |i|
  fn      = Faker::Name.first_name
  ln      = Faker::Name.last_name
  country = COUNTRIES_WITH_CURRENCY.keys.sample

  {
    first_name:        fn,
    last_name:         ln,
    email:             "#{fn.downcase}.#{ln.downcase}.#{i}@example.com",
    job_title:         Faker::Job.title,
    department:        Faker::Commerce.department(max: 1),
    country:           country,
    salary:            Faker::Number.between(from: 30_000.0, to: 200_000.0).round(2),
    currency:          COUNTRIES_WITH_CURRENCY[country],
    hire_date:         Faker::Date.between(from: 10.years.ago, to: Date.today),
    employment_status: Faker::Number.between(from: 0, to: 1) > 0.8 ? 1 : 0,
    created_at:        Time.current,
    updated_at:        Time.current
  }
end
puts "Inserting in batches of #{BATCH_SIZE}..."
records.each_slice(BATCH_SIZE) do |batch|
  Employee.insert_all(batch)
end
puts "Done! #{Employee.count} employees seeded."