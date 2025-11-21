require "sinatra/activerecord"

set :database, {
  adapter: "sqlite3",
  database: "db/main.sqlite3"
}
