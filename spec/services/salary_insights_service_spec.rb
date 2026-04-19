require 'rails_helper'

RSpec.describe SalaryInsightsService do
  before do
    create(:employee, country: 'India', job_title: 'Engineer', salary: 60000, email: '1@ex.com')
    create(:employee, country: 'India', job_title: 'Engineer', salary: 80000, email: '2@ex.com')
    create(:employee, country: 'India', job_title: 'Designer', salary: 50000, email: '3@ex.com')
    create(:employee, country: 'United States', job_title: 'Engineer', salary: 150000, email: '4@ex.com')
    create(:employee, country: 'United States', job_title: 'Manager', salary: 180000, email: '5@ex.com')
    create(:employee, country: 'Germany', job_title: 'Designer', salary: 90000, email: '6@ex.com')
  end

  subject(:result) { described_class.new.call(params) }
  let(:params) { {} }

  describe '#call' do
    it 'returns all insight keys' do
      expect(result).to include(:by_country, :by_country_and_title, :top_paying_titles, :headcount_by_country, :salary_distribution)
    end
  end

  describe 'by_country' do
    let(:params) { { country: 'India' } }

    it 'computes correct avg for country' do
      stat = result[:by_country].first
      expect(stat.avg_salary.to_f).to eq(63333.33)
    end
  end

  describe 'by_country_and_title' do
    let(:params) { { country: 'India', job_title: 'Engineer' } }

    it 'computes correct avg for country + title' do
      stat = result[:by_country_and_title].first
      expect(stat.avg_salary.to_f).to eq(70000.0)
    end
  end

  describe 'top_paying_titles' do
    it 'returns titles ordered by avg salary descending' do
      titles = result[:top_paying_titles]
      avg_salaries = titles.map { |t| t.avg_salary.to_f }
      expect(avg_salaries).to eq(avg_salaries.sort.reverse)
    end

    it 'returns correct avg for the top title' do
      top = result[:top_paying_titles].first
      expect(top.job_title).to eq('Manager')
      expect(top.avg_salary.to_f).to eq(180000.0)
    end

    it 'includes employee count' do
      top = result[:top_paying_titles].first
      expect(top.employee_count).to eq(1)
    end

    it 'limits results to 10 by default' do
      expect(result[:top_paying_titles].to_a.size).to be <= 10
    end
  end

  describe 'headcount_by_country' do
    it 'returns correct counts per country' do
      counts = result[:headcount_by_country]
      expect(counts['India']).to eq(3)
      expect(counts['United States']).to eq(2)
      expect(counts['Germany']).to eq(1)
    end

    it 'does not include countries with no active employees' do
      counts = result[:headcount_by_country]
      expect(counts.keys).to match_array(['India', 'United States', 'Germany'])
    end
  end

  describe 'salary_distribution' do
    it 'returns bucket data' do
      buckets = result[:salary_distribution]
      expect(buckets).not_to be_empty
      expect(buckets.first).to respond_to(:bucket, :count, :range_min, :range_max)
    end

    it 'covers all employees across buckets' do
      total = result[:salary_distribution].sum { |b| b.count }
      expect(total).to eq(6)
    end

    it 'returns buckets in ascending order' do
      bucket_numbers = result[:salary_distribution].map(&:bucket)
      expect(bucket_numbers).to eq(bucket_numbers.sort)
    end
  end
end