module Api
  module V1
    class EmployeesController < BaseController
      def index
        employees = Employee.all
        employees = employees.where(country: params[:country])     if params[:country].present?
        employees = employees.where(job_title: params[:job_title]) if params[:job_title].present?
        employees = employees.where("first_name ILIKE :q OR last_name ILIKE :q OR email ILIKE :q",
                                    q: "%#{params[:search]}%")   if params[:search].present?
        employees = employees.order(sort_column => sort_direction)
        employees = employees.page(params[:page]).per(params[:per_page] || 25)

        render json: {
          employees: employees,
          meta: {
            current_page: employees.current_page,
            total_pages:  employees.total_pages,
            total_count:  employees.total_count
          }
        }
      end

      def show
        render json: employee
      end

      def create
        emp = Employee.create!(employee_params)
        render json: emp, status: :created
      end

      def update
        employee.update!(employee_params)
        render json: employee
      end

      def destroy
        employee.destroy
        head :no_content
      end

      private

      def employee
        @employee ||= Employee.find(params[:id])
      end

      def employee_params
        params.require(:employee).permit(
          :first_name, :last_name, :email, :job_title,
          :department, :country, :salary, :currency,
          :hire_date, :employment_status
        )
      end

      def sort_column
        %w[first_name last_name salary country job_title hire_date].include?(params[:sort]) ? params[:sort] : 'created_at'
      end

      def sort_direction
        %w[asc desc].include?(params[:direction]) ? params[:direction] : 'desc'
      end
    end
  end
end