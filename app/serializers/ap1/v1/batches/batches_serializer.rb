class Ap1::V1::Batches::BatchesSerializer < ActiveModel::Serializer
  attributes :id, :name, :course_id, :course_name, :school_id, :school_name

  def course_name
    object.course.name
  end

  def school_id
    object.course.school_id
  end

  def school_name
    object.course.school.name
  end

end
