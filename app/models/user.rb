class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  
  has_many :transactions, dependent: :destroy
  
  validates :name, presence: true
  validates :role, inclusion: { in: %w[admin user] }, allow_nil: true
  
  # Default role is 'user'
  after_initialize :set_default_role, if: :new_record?
  
  def admin?
    role == 'admin'
  end
  
  def user?
    role == 'user' || role.blank?
  end
  
  private
  
  def set_default_role
    self.role ||= 'user'
  end
end
