FactoryBot.define do
  factory :employee do
    first_name { "MyString" }
    last_name { "MyString" }
    email { "MyString" }
    job_title { "MyString" }
    department { "MyString" }
    country { "MyString" }
    salary { "9.99" }
    currency { "MyString" }
    hire_date { "2026-04-18" }
    employment_status { 1 }
  end
end
