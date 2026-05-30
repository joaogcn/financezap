class ExpensesController < ApplicationController
  before_action :set_expense, only: [ :edit, :update, :destroy ]
  before_action :load_form_dependencies, only: [ :new, :create, :edit, :update ]

  def index
    @expenses = Expense.includes(:category, :user).recent_first
  end

  def new
    @expense = Expense.new(expense_date: Date.current)
  end

  def create
    @expense = Expense.new(expense_params)

    if @expense.save
      redirect_to expenses_path, notice: "Gasto criado com sucesso."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @expense.update(expense_params)
      redirect_to expenses_path, notice: "Gasto atualizado com sucesso."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @expense.destroy
    redirect_to expenses_path, notice: "Gasto removido com sucesso."
  end

  private

  def set_expense
    @expense = Expense.find(params[:id])
  end

  def load_form_dependencies
    @users = User.order(:name)
    @categories = Category.ordered
    @groups = WhatsAppGroup.order(:name)
  end

  def expense_params
    params.require(:expense).permit(:user_id, :category_id, :whats_app_group_id, :description, :value, :expense_date, :raw_message)
  end
end
