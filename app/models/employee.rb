class Employee < ApplicationRecord

  enum :employment_status, { active: 0, inactive: 1 }

  validates :first_name, :last_name, :job_title, :department, :country, :hire_date, presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false },
            format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :salary, presence: true, numericality: { greater_than: 0 }
  validates :currency, presence: true

  def full_name
    "#{first_name} #{last_name}"
  end

end
