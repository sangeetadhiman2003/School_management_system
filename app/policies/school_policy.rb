class SchoolPolicy < ApplicationPolicy
  def create?
    user.admin? || user.school_admin?
  end

  def update?
    user.admin? || (user.school_admin? && record.school_admin_id == user.id)
  end

  def destroy?
    user.admin? || (user.school_admin? && record.school_admin_id == user.id)
  end

  def show?
    user.admin? || (user.school_admin? && record.school_admin_id == user.id)
  end

  def school_course_list?
    user.school_admin?
  end

  def student_enrollment_request_list?
    user.school_admin?
  end

  def school_batch_list?
    user.school_admin?
  end

  def student_list?
    user.school_admin?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.admin?
        scope.all
      elsif user.school_admin?
        scope.where(school_admin_id: user.id)
      else
        scope.none
      end
    end
  end
end
