namespace :demo do
  desc "Delete demo families and guest accounts older than a day"
  task clean_up: :environment do
    puts "Deleted #{DemoFamily.clean_up} demo account(s)."
  end

  desc "Put the shared demo accounts back to the starting story, for example before recording a video"
  task reset_story: :environment do
    DemoFamily.reset_shared_story!
  end
end
