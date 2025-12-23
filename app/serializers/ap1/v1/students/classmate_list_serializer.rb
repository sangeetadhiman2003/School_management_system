class Ap1::V1::Students::ClassmateListSerializer < ActiveModel::Serializer
  attributes :id, :name, :email, :batch_id, :batch_name, :school_id, :school_name

  def batch_id
    object.batches.first.
  end

  def batch_name
  end

  def school_id
  end

  def school_name
  end

end
