class Api::V1::CoursesController < ApplicationController
  before_action :set_course, only: [:show, :update, :destroy]

  #GET api/v1/courses
  def index
    courses = policy_scope(Course)
    render json: {success: true, courses: ActiveModelSerializers::SerializableResource.new(courses, each_serializer:  Ap1::V1::Courses::CoursesSerializer)}
  end

  #POST api/v1/courses
  def create
    school = current_user.schools.find(params[:school_id])
    @course = school.courses.new(course_params)
    authorize @course
    if @course.save
      render json: { success: true, course: @course }, status: :created
    else
      render json: { success: false, errors: @course.errors.full_messages }, status: :unprocessable_entity
    end
  end

  #GET api/v1/courses/:id
  def show
    render json: {success: true, course: Ap1::V1::Courses::CoursesSerializer.new(@course)}
  end

  #PATCH api/v1/courses/:id
  def update
    authorize @course
    if @course.update(course_params)
      render json: { success: true, course: @course}
    else
      render json: { sucess: false, errors: @course.errors.full_messages }, status: :unprocessable_entity
    end
  end

  #DELETE api/v1/courses/:id
  def destroy
    authorize @course
    @course.destroy
    render json: {success: true, message: "Deleted Successfully" }
  end

  private

  def set_course
    @course = Course.find(params[:id])
  end

  def course_params
    params.require(:course).permit(:name)
  end
end
