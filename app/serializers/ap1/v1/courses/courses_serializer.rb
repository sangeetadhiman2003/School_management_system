class Ap1::V1::Courses::CoursesSerializer < ActiveModel::Serializer
  attributes :id, :name, :school_id, :school_name, :principal_name, :school_email, :school_phone_number

  def school_name
    object.school.name
  end

  def principal_name
    object.school.principal_name
  end

  def school_email
    object.school.email
  end

  def school_phone_number
    object.school.phone_number
  end

end
