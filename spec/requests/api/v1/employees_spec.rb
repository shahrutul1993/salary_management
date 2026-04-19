require 'rails_helper'

RSpec.describe 'Api::V1::Employees', type: :request do
  let!(:employee) { create(:employee) }
  let(:valid_attrs) do
    { employee: attributes_for(:employee, email: 'new@example.com') }
  end

  describe 'GET /api/v1/employees/:id' do
    it 'returns the employee' do
      get "/api/v1/employees/#{employee.id}"
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)['id']).to eq(employee.id)
    end

    it 'returns 404 for missing record' do
      get '/api/v1/employees/0'
      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'POST /api/v1/employees' do
    it 'creates an employee' do
      expect {
        post '/api/v1/employees', params: valid_attrs
      }.to change(Employee, :count).by(1)
      expect(response).to have_http_status(:created)
    end

    it 'returns errors for invalid data' do
      post '/api/v1/employees', params: { employee: { first_name: '' } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'PATCH /api/v1/employees/:id' do
    it 'updates the employee' do
      patch "/api/v1/employees/#{employee.id}", params: { employee: { salary: 99999 } }
      expect(response).to have_http_status(:ok)
      expect(employee.reload.salary).to eq(99999)
    end
  end

  describe 'DELETE /api/v1/employees/:id' do
    it 'deletes the employee' do
      expect {
        delete "/api/v1/employees/#{employee.id}"
      }.to change(Employee, :count).by(-1)
      expect(response).to have_http_status(:no_content)
    end
  end

  describe 'GET /api/v1/employees' do
    before { create_list(:employee, 3) }

    it 'returns paginated employees' do
      get '/api/v1/employees'
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body['employees'].size).to eq(4)
      expect(body['meta']).to include('current_page', 'total_pages', 'total_count')
    end

    it 'filters by country' do
      create(:employee, country: 'India', email: 'in@example.com')
      get '/api/v1/employees', params: { country: 'India' }
      body = JSON.parse(response.body)
      expect(body['employees'].all? { |e| e['country'] == 'India' }).to be true
    end

    it 'searches by name' do
      create(:employee, first_name: 'Zara', email: 'zara@example.com')
      get '/api/v1/employees', params: { search: 'Zara' }
      body = JSON.parse(response.body)
      expect(body['employees'].any? { |e| e['first_name'] == 'Zara' }).to be true
    end
  end
end


