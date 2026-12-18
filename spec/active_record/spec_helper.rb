require "sqlite3"
require "active_record"
require "tradedoc/active_record"

ActiveRecord::Base.establish_connection(adapter: "sqlite3", database: ":memory:")
ActiveRecord::Schema.verbose = false
ActiveRecord::Schema.define { create_table(:documents) { |t| t.text :data } }
