# frozen_string_literal: true

class GuestPolicy < ApplicationPolicy
  def index?
    site_owner? || admin?
  end

  def show?
    site_owner? || admin?
  end

  def create?
    site_owner? || admin?
  end

  def update?
    site_owner? || admin?
  end

  def destroy?
    site_owner? || admin?
  end

  def import?
    site_owner? || admin?
  end

  def export?
    site_owner? || admin?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.admin?
        scope.all
      else
        scope.joins(:site).where(sites: { user_id: user.id })
      end
    end
  end

  private

  def site_owner?
    record.site.user_id == user.id
  end

  def admin?
    user.admin?
  end
end
