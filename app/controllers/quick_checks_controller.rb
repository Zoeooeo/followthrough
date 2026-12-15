# Checking reported fixes one at a time, full screen, for a relative standing in the resident's room.
# Each answer is saved as a recheck right away, without logging a whole visit.
class QuickChecksController < ApplicationController
  before_action :set_resident

  def show
    @skipped_ids = skipped_ids
    @remaining = checkable_concerns
    @concern = @remaining.first
  end

  def create
    concern = checkable_concerns.find { |candidate| candidate.id == params[:concern_id].to_i }
    return redirect_to(next_check_path, alert: "That fix is not waiting for your check.") unless concern

    recheck = concern.rechecks.build(checked_by: current_user, result: params[:result])
    if recheck.save
      UsageEvent.record("recheck_recorded")
      redirect_to next_check_path, notice: "Saved: #{concern.title}, #{Recheck::CHOICES.fetch(recheck.result).downcase}."
    else
      redirect_to next_check_path, alert: recheck.errors.full_messages.to_sentence
    end
  end

  private

  # Fixes staff say are done that this relative did not open, their own assignments first.
  def checkable_concerns
    @resident.care_concerns.status_reported_fixed.where.not(opened_by: current_user).where.not(id: skipped_ids)
             .includes(:signal_item, :staff_responses).order(:created_at)
             .to_a.partition { |concern| concern.assigned_to_id == current_user.id }.flatten
  end

  # Fixes passed over with "Skip for now", carried in the address so nothing is saved for them.
  def skipped_ids
    Array(params[:skipped]).map(&:to_i)
  end

  def next_check_path
    resident_quick_check_path(@resident, skipped: skipped_ids.presence)
  end
end
