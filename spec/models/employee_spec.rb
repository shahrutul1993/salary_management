require 'rails_helper'

RSpec.describe Employee, type: :model do
  describe 'validations' do
    subject { build(:employee) }

    it { should validate_presence_of(:first_name) }
    it { should validate_presence_of(:last_name) }
    it { should validate_presence_of(:email) }
    it { should validate_uniqueness_of(:email).case_insensitive }
    it { should validate_presence_of(:job_title) }
    it { should validate_presence_of(:department) }
    it { should validate_presence_of(:country) }
    it { should validate_presence_of(:salary) }
    it { should validate_numericality_of(:salary).is_greater_than(0) }
    it { should validate_presence_of(:hire_date) }
  end

  describe 'enums' do
    it { should define_enum_for(:employment_status).with_values(active: 0, inactive: 1) }
  end

  describe '#full_name' do
    it 'returns first + last' do
      emp = build(:employee, first_name: 'Jane', last_name: 'Doe')
      expect(emp.full_name).to eq('Jane Doe')
    end
  end
end
