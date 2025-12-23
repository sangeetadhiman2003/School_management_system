class BatchPolicy < ApplicationPolicy
  def create?
    user.admin? || user.school_admin?
  end

  def update?
    user.admin? || user.school_admin?
  end

  def destroy?
    user.admin? || user.school_admin?
  end

  def show?
    user.admin? || user.school_admin?
  end

  def show_student_list?
    user.admin? || user.school_admin?
  end

end
