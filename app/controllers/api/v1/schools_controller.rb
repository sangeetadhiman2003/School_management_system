class Api::V1::SchoolsController < ApplicationController
  before_action :set_school, only: [:school_course_list, :student_enrollment_request_list, :school_batch_list, :student_list, :show, :update, :destroy]

  #GET api/v1/schools
  def index
    @schools = policy_scope(School)
    render json: {success: true, schools: @schools}
  end

  #POST api/v1/schools
  def create
    @school = School.new(school_params)
    @school.school_admin_id = params[:school_admin_id] || current_user.id
    authorize @school
    if @school.save
      render json: { success: true, school: @school}, status: :created
    else
      render json: { success: false, errors: @school.errors.full_messages }, status: :unprocessable_entity
    end
  end

  #GET api/v1/schools/:id
  def show
    authorize @school
    render json: {success: true, school: @school}
  end

  #PATCH api/v1/schools/:id
  def update
    authorize @school
    if @school.update(school_params)
      render json: { success: true, school: @school}
    else
      render json: { success: false, errors: @school.errors.full_messages }, status: :unprocessable_entity
    end
  end

  #GET api/v1/schools/:id/school_course_list
  def school_course_list
    authorize @school
    course_list = @school.courses
    render json: { success: true, course_list: ActiveModelSerializers::SerializableResource.new(course_list, each_serializer:  Ap1::V1::Courses::CoursesSerializer)}
  end

  #GET api/v1/schools/:id/student_enrollment_request_list
  def student_enrollment_request_list
    authorize @school
    enrollment_request = Enrollment.joins(batch: :course).where(courses: { school_id: @school.id })
    render json: {success: true, enrollment_request: ActiveModelSerializers::SerializableResource.new(enrollment_request, each_serializer:  Ap1::V1::Enrollments::EnrollmentsSerializer).as_json}
  end

  #GET api/v1/schools/:id/school_batch_list
  def school_batch_list
    authorize @school
    batch_list = Batch.joins(:course).where(courses: { school_id: @school.id })
    render json: {success: true, batch_list: ActiveModelSerializers::SerializableResource.new(batch_list, each_serializer: Ap1::V1::Batches::BatchesSerializer).as_json }
  end

  #GET api/v1/schools/:id/student_list
  def student_list
    authorize @school
    student_list = User.where(role: :student, school_id: @school.id).select(:id, :name, :email)
    render json: {success: true, student_list: student_list }
  end

  #DELETE api/v1/schools/:id
  def destroy
    authorize @school
    @school.destroy
    render json: {success: true, message: "Deleted Successfully" }
  end

  private

  def set_school
    @school = School.find(params[:id])
  end

  def school_params
    params.require(:school).permit(:name, :address, :principal_name, :phone_number, :email, :established_year)
  end
end
