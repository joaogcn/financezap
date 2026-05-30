class MonthlySummary
  attr_reader :user, :date

  def initialize(user:, date: Date.current)
    @user = user
    @date = date
  end

  def total_spent
    expenses.sum(:value)
  end

  def expenses_by_category
    expenses.joins(:category)
            .group("categories.name")
            .sum(:value)
            .sort_by { |_, total| -total }
  end

  def recent_expenses(limit: 8)
    expenses.includes(:category).recent_first.limit(limit)
  end

  def budgets_with_usage
    user.budgets.for_period(date).includes(:category).sort_by { |budget| budget.category.name }
  end

  private

  def expenses
    @expenses ||= user.expenses.for_month(date)
  end
end
