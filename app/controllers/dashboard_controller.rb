class DashboardController < ApplicationController
  def index
    @reference_date = Date.current
    @user = current_user
    @summary = MonthlySummary.new(user: @user, date: @reference_date)
    @total_spent = @summary.total_spent
    @expenses_by_category = @summary.expenses_by_category
    @recent_expenses = @summary.recent_expenses
    @budgets = @summary.budgets_with_usage
  end

  private

  def current_user
    User.first || User.new(name: "Usuario principal")
  end
end
