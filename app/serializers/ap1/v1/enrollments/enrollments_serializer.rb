class Ap1::V1::Enrollments::EnrollmentsSerializer < ActiveModel::Serializer
  attributes :id, :student_name, :student_email, :batch_id, :batch_name, :course_id, :course_name, :request_status, :school_name, :principal_name

  def student_name
    object.student.name
  end

  def student_email
    object.student.email
  end

  def batch_id
    object.batch_id
  end

  def batch_name
    object.batch.name
  end

  def course_id
    object.batch.course_id
  end

  def course_name
    object.batch.course.name
  end

  def request_status
    object.status
  end

  def school_name
    object.batch.course.school.name
  end

  def principal_name
    object.batch.course.school.principal_name
  end

end
