# The five-step guide for people new to FollowThrough. Each step explains one part of the app.
class ToursController < ApplicationController
  STEPS = 5

  def show
    @step = params[:step].to_i.clamp(1, STEPS)
  end

  # Finishing or hiding the guide stops the home page from offering it. Guide in the toolbar still opens it.
  def update
    current_user.update!(tour_finished_at: Time.current)
    redirect_to root_path, notice: "You can open the guide again any time from Guide at the top of the page."
  end
end
