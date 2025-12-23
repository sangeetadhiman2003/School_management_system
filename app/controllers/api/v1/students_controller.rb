class Api::V1::StudentsController < ApplicationController

  # Student requests enrollment
  def student_requests_enrollment
    @enrollment = Enrollment.new(student_id: current_user.id, batch_id: params[:batch_id], status: "pending")
    if @enrollment.save
      render json: { success:true, message: "Request send Successfully", enrollment: @enrollment}, status: :created
    else
      render json: { errors: @enrollment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def batch_list
    if current_user.student?
      school = current_user.school
      if school
        courses_with_batches = school.courses.includes(:batches).map do |course|
          {
            id: course.id,
            name: course.name,
            batches: course.batches.map { |b| { id: b.id, name: b.name } }
          }
        end
        render json: {
          success: true,
          school_name: school.name,
          courses: courses_with_batches
        }
      else
        render json: { success: false, message: "Student is not assigned to a school" }
      end
    else
      render json: { success: false, message: "Not a student" }
    end
  end


   # Students see classmates
   def classmates_list
    if current_user.student?
      batch_ids = current_user.batches.pluck(:id)
      classmates = User.joins(:batches)
                 .where(batches: { id: batch_ids })
                 .where.not(id: current_user.id)
                 .select('users.id, users.name, users.email, batches.name AS batch_name')

      render json: classmates
    else
      render json: { error: 'Unauthorized' }, status: :forbidden
    end
  end

  private

  def set_enrollment
    @enrollment = Enrollment.find(params[:id])
  end

end
