class Api::V1::BatchesController < ApplicationController
  before_action :set_batch, only: [:show, :update, :destroy, :show_student_list]
  before_action :set_course, only: [:create]

  #GET api/v1/batches
  def index
    if current_user.admin? || current_user.school_admin?
      batches = Batch.joins(course: :school).all
    end
    render json: { success: true, batches: ActiveModelSerializers::SerializableResource.new(batches, each_serializer: Ap1::V1::Batches::BatchesSerializer).as_json }
  end

  #POST api/v1/batches
  def create
    @batch = @course.batches.new(batch_params)
    authorize @batch
    if @batch.save
      render json: { success: true,  batch:Ap1::V1::Batches::BatchesSerializer.new(@batch).as_json }, status: :created
    else
      render json: { success: false, errors: @batch.errors.full_messages }, status: :unprocessable_entity
    end
  end

  #GET api/v1/batches/:id
  def show
    render json: { success: true, batch:Ap1::V1::Batches::BatchesSerializer.new(@batch).as_json }
  end

  #PATCH api/v1/batches/:id
  def update
    authorize @batch
    if @batch.update(batch_params)
      render json: { success: true, batch:Ap1::V1::Batches::BatchesSerializer.new(@batch).as_json }
    else
      render json: { success: false, errors: @batch.errors.full_messages }, status: :unprocessable_entity
    end
  end

  #DELETE api/v1/batches/:id
  def destroy
    authorize @batch
    @batch.destroy
    render json: { success: true, message: "Deleted Successfully" }
  end

  #GET api/v1/batches/:id/show_student_list
  def show_student_list
    authorize @batch, :show_student_list?
    @classmates = @batch.students
    render json: { success: true, classmates: @classmates }
  end

  private

  def set_batch
    @batch = Batch.find(params[:id])
  end

  def set_course
    @course = Course.find(params[:course_id])
  end

  def batch_params
    params.require(:batch).permit(:name, :course_id)
  end
end
