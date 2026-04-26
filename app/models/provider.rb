# == Schema Information
#
# Table name: providers
# Database name: primary
#
#  id               :bigint           not null, primary key
#  file_name_prefix :string
#  name             :string
#  provider_type    :string
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  old_id           :integer
#
# Indexes
#
#  index_providers_on_old_id  (old_id) UNIQUE
#
class Provider < ApplicationRecord
  has_many :branches
  has_many :regions, through: :branches
  has_many :contributors
  has_many :users, through: :contributors
  has_many :topics
  has_many :beacon_providers, dependent: :destroy
  has_many :beacons, through: :beacon_providers

  validates :name, :provider_type, presence: true
  validates :name, uniqueness: true

  # custom validation method for if topics exist
  validate :file_name_prefix_not_editable_if_topics_exist, on: :update

  def file_name_prefix_not_editable_if_topics_exist
    if topics.exists? && will_save_change_to_file_name_prefix?
      errors.add(:file_name_prefix, "cannot be changed when topics exist")
    end
  end

end
