module Api
  module V1
    class SalaryInsightsController < BaseController
      def index
        insights = SalaryInsightsService.new.call(
          country: params[:country],
          job_title: params[:job_title]
        )
        render json: insights
      end
    end
  end
end