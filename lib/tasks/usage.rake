namespace :usage do
  desc "Print daily usage counts as CSV, for example: heroku run bin/rails usage:report > usage.csv"
  task report: :environment do
    print UsageReport.new.to_csv
  end
end
