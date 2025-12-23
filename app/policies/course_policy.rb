class CoursePolicy < ApplicationPolicy
  def create?; user.admin? || user.school_admin?; end
  def update?; user.admin? || user.school_admin?; end
  def destroy?; user.admin? || user.school_admin?; end
  def show?; true; end

  def index?
    user.admin? || user.school_admin?
  end

  class Scope < Scope
    def resolve
      if user.admin?
        scope.all
      elsif user.school_admin?
        scope.joins(:school).where(schools: { school_admin_id: user.id })
      else
        scope.none
      end
    end
  end

end
