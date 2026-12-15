class ApplicationMailer < ActionMailer::Base
  default from: ENV["SMTP_FROM"].presence || "from@example.com"
  layout "mailer"
end
