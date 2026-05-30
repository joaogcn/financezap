class BudgetsController < ApplicationController
  before_action :set_budget, only: [ :edit, :update, :destroy ]
  before_action :load_form_dependencies, only: [ :index, :create, :edit, :update ]

  def index
    @budgets = Budget.includes(:user, :category).order(year: :desc, month: :desc)
    @budget = Budget.new(month: Date.current.month, year: Date.current.year)
  end

  def create
    @budget = Budget.new(budget_params)

    if @budget.save
      redirect_to budgets_path, notice: "Limite criado com sucesso."
    else
      @budgets = Budget.includes(:user, :category).order(year: :desc, month: :desc)
      render :index, status: :unprocessable_entity
    end
  end

  def edit
    @budgets = Budget.includes(:user, :category).order(year: :desc, month: :desc)
  end

  def update
    if @budget.update(budget_params)
      redirect_to budgets_path, notice: "Limite atualizado com sucesso."
    else
      @budgets = Budget.includes(:user, :category).order(year: :desc, month: :desc)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @budget.destroy
    redirect_to budgets_path, notice: "Limite removido com sucesso."
  end

  private

  def set_budget
    @budget = Budget.find(params[:id])
  end

  def load_form_dependencies
    @users = User.order(:name)
    @categories = Category.ordered
  end

  def budget_params
    params.require(:budget).permit(:user_id, :category_id, :limit_amount, :month, :year)
  end
end
