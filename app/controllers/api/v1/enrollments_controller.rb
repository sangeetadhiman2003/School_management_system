class Api::V1::EnrollmentsController < ApplicationController
  before_action :set_enrollment, only: [:update]

  #PATCH api/v1/enrollments/:id
  def update
    authorize @enrollment
    if params[:status] && Enrollment.statuses.keys.include?(params[:status])
      @enrollment.update(status: params[:status])
      render json:{ success: true, enrollment: Ap1::V1::Enrollments::EnrollmentsSerializer.new(@enrollment)}
    else
      render json: { success: false, errors: 'Invalid status' }, status: :unprocessable_entity
    end
  end

  #GET api/v1/enrollments
  def index
    if current_user.admin? || current_user.school_admin?
      if params[:status].present?
        enrollments = Enrollment.where(status: params[:status])
      else
        enrollments = Enrollment.all
      end
      render json: {success: true, enrollments: ActiveModelSerializers::SerializableResource.new(enrollments, each_serializer:  Ap1::V1::Enrollments::EnrollmentsSerializer)}
    else
      render json: { success: false, error: 'Unauthorized' }, status: :forbidden
    end
  end

  private

  def set_enrollment
    @enrollment = Enrollment.find(params[:id])
  end
end
