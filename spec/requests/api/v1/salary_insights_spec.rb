require 'rails_helper'

RSpec.describe 'Api::V1::SalaryInsights', type: :request do
  before do
    create(:employee, country: 'India', job_title: 'Software Engineer', salary: 80000, email: 'a@example.com')
    create(:employee, country: 'India', job_title: 'Software Engineer', salary: 120000, email: 'b@example.com')
    create(:employee, country: 'India', job_title: 'Designer', salary: 70000, email: 'c@example.com')
    create(:employee, country: 'United States', job_title: 'Software Engineer', salary: 150000, email: 'd@example.com')
  end

  describe 'GET /api/v1/salary_insights' do
    it 'returns insights' do
      get '/api/v1/salary_insights'
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body).to include('by_country', 'by_country_and_title', 'top_paying_titles', 'headcount_by_country')
    end

    it 'filters by country' do
      get '/api/v1/salary_insights', params: { country: 'India' }
      body = JSON.parse(response.body)
      expect(body['by_country'].length).to eq(1)
      expect(body['by_country'][0]['country']).to eq('India')
    end

    it 'returns correct min/max/avg for a country' do
      get '/api/v1/salary_insights', params: { country: 'India' }
      stats = JSON.parse(response.body)['by_country'][0]
      expect(stats['min_salary'].to_f).to eq(70000.0)
      expect(stats['max_salary'].to_f).to eq(120000.0)
      expect(stats['avg_salary'].to_f).to eq(90000.0)
    end
  end

end