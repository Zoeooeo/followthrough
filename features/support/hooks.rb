# Every scenario starts with no demo families counted against the rate limit (see DemosController).
Before do
  DemosController::DEMO_LIMIT_STORE.clear
end
