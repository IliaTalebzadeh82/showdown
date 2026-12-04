# Websocket connections don't survive a server restart, so nobody is online at boot.
Rails.application.config.after_initialize do
  next unless defined?(Rails::Server)

  Participant.update_all(online_count: 0)
rescue ActiveRecord::ActiveRecordError
  nil # database not set up yet (first boot before db:prepare)
end
