class EnrollmentPolicy < ApplicationPolicy
  def create?
    user.student?
  end

  def update?
    user.admin? || user.school_admin?
  end

  def show?
    user.student? || user.admin? || user.school_admin?
  end

  def classmates_list?
    user.student?
  end

end
