# frozen_string_literal: true

class SitePolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    owner? || admin?
  end

  def create?
    return false unless user.present?
    return true if admin?

    user.can_create_site?
  end

  def update?
    owner? || admin?
  end

  def destroy?
    owner? || admin?
  end

  def publish?
    owner? || admin?
  end

  def wizard?
    owner? || admin?
  end

  def check_password?
    true # Public sites can be accessed with password
  end

  # AI generation policies
  def generate_ai?
    return false unless owner? || admin?

    user.can_use_ai?
  end

  def generate_website?
    return false unless owner? || admin?

    user.can_use_ai?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.admin?
        scope.all
      else
        scope.where(user: user)
      end
    end
  end

  private

  def owner?
    record.user_id == user.id
  end

  def admin?
    user.admin?
  end
end
