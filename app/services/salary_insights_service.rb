class SalaryInsightsService
  def call(params={})
    {
      by_country: country_stats(params[:country]),
      by_country_and_title: country_title_stats(params[:country], params[:job_title]),
      top_paying_titles: top_paying_titles(limit: 10),
      headcount_by_country: headcount_by_country,
      salary_distribution: salary_distribution
    }
  end

  private
  def country_stats(country = nil)
    scope = Employee.active
    scope = scope.where(country: country) if country.present?
    scope.group(:country).order('country').select(
      'country',
      'MIN(salary)  AS min_salary',
      'MAX(salary)  AS max_salary',
      'ROUND(AVG(salary), 2) AS avg_salary',
      'COUNT(*)     AS employee_count'
    )
  end

  def country_title_stats(country=nil,job_title=nil)
    Employee.active.where(country: country.presence)
            .where(job_title: job_title.presence)
            .select(
              'country',
              'job_title',
              'ROUND(AVG(salary), 2) AS avg_salary',
              'COUNT(*) AS employee_count'
            ).group(:country, :job_title).order('country','job_title')

  end

  def top_paying_titles(limit: 10)
    Employee.active
            .group(:job_title)
            .order(Arel.sql('ROUND(AVG(salary), 2) DESC'))
            .limit(limit)
            .select('job_title, ROUND(AVG(salary), 2) AS avg_salary, COUNT(*) AS employee_count')
  end

  def headcount_by_country
    Employee.active.group(:country).count
  end

  def salary_distribution
    bucket_expr = Arel.sql("width_bucket(salary, 30000, 200000, 5)")

    Employee.active.select(
      "width_bucket(salary, 30000, 200000, 5) AS bucket",
      "COUNT(*) AS count",
      "MIN(salary) AS range_min",
      "MAX(salary) AS range_max"
    ).group(bucket_expr).order(bucket_expr)
  end

end