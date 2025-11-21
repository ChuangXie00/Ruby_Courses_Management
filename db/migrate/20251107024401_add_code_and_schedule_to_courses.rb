class AddCodeAndScheduleToCourses < ActiveRecord::Migration[8.1]
  def change
    add_column :courses, :code, :string

    add_column :courses, :start_date, :date
    add_column :courses, :end_date, :date

    # 7 digits string representing days of the week (Mon to Sun), e.g., "1110000"
    add_column :courses, :days_of_week, :string

    add_column :courses, :start_time, :time
    add_column :courses, :end_time, :time
  end
end
