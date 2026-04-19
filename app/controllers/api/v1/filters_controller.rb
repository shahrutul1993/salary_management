# app/controllers/api/v1/filters_controller.rb
module Api
  module V1
    class FiltersController < BaseController
      def index
        render json: {
          countries:  Employee.distinct.order(:country).pluck(:country),
          job_titles: Employee.distinct.order(:job_title).pluck(:job_title),
          departments: Employee.distinct.order(:department).pluck(:department)
        }
      end
    end
  end
end