require "sinatra"
require "sinatra/activerecord"

require_relative "config/database"

require_relative "models/user"
require_relative "models/course"

enable :sessions


############# Courses Routes ##############

get "/" do
  set_flash :info, "Welcome to the Course Management System! Hello, world!"
  redirect "/courses"
end

# list all courses
get "/courses" do
  @query = (params[:q] || "").strip

  if @query.empty?
    @courses = Course.all.order(:id)
  else
    # query courses by title(left or right match)
    @courses = Course.where("title LIKE ?", "%#{@query}%").order(:id)
  end

  erb :"courses/index"
end



# new
get "/courses/new" do
  require_login
  erb :"courses/new"
end

# show detail by id
get "/courses/:id" do
  @course = Course.find(params[:id])
  erb :"courses/show"
end

# edit page
get "/courses/:id/edit" do
  require_login

  @course = Course.find(params[:id])
  erb :"courses/edit"
end

# update course
post "/courses/:id" do
  require_login

  @course = Course.find(params[:id])
  @title = (params[:title] || "").strip
  @teacher = (params[:teacher] || "").strip
  @credit_str = (params[:credit] || "").strip
  @description = params[:description] || ""
  @code = (params[:code] || "").strip

  errors = []
  errors << "Title cannot be empty." if @title.empty?

  if @credit_str.empty? || @credit_str !~ /\A\d+\z/ || @credit_str.to_i <= 1
    errors << "Credit must be a positive number."
  end

  if errors.any?
    set_flash :error, errors.join(" ")
    # keep the entered values
    @title = @title
    @teacher = @teacher 
    @credit = @credit_str.to_i
    @description = @description
    @code = @code
    return erb :"courses/edit"
  end

  @course.update(
    title: @title,
    description: @description,
    teacher: @teacher,
    credit: @credit_str.to_i,
    code: @code.empty? ? nil : @code
  )

  set_flash :success, "Course updated."
  redirect "/courses/#{@course.id}"
end

# delete course
post "/courses/:id/delete" do
  require_login

  course = Course.find(params[:id])
  course.destroy
  set_flash :success, 'Course deleted.'
  redirect "/courses"
end

# create course
post "/courses" do
  require_login

  @title = (params[:title] || "").strip
  @teacher = (params[:teacher] || "").strip
  @credit_str = (params[:credit] || "").strip
  @description = params[:description] || ""
  @code = (params[:code] || "").strip

  ############# Validation Rules ##############
  errors = []
  errors << "Title cannot be empty." if @title.empty?
  errors << "Code cannot be empty." if @code.empty?

  if @credit_str.empty? || @credit_str !~ /\A\d+\z/ || @credit_str.to_i <= 1
    errors << "Credit must be a positive number." 
  end
  

  if errors.any?
    set_flash :error, errors.join(" ")
    # keep the entered values
    @title = @title
    @teacher = @teacher
    @credit = @credit_str
    @description = @description
    @code = @code
    return erb :"courses/new"
  end
  #######################################

  course = Course.new(
    title: @title,
    teacher: @teacher,
    credit: @credit_str.to_i,
    description: @description,
    code: (@code.nil? || @code.empty?) ? nil : @code
  )

  if course.save
    set_flash :success, 'Course created.'
    redirect "/courses"
  else
    set_flash :error, 'Error saving course.'
    erb :"courses/new"
  end
end

############# End Courses Routes ##############



############# Users Routes ##############

# signup page
get "/signup" do
  erb :"auth/signup"
end

# deal with signup
post "/signup" do
  username = params[:username].to_s.strip
  password = params[:password].to_s

  errors = []
  errors << "Username cannot be empty." if username.empty?
  errors << "Password cannot be empty." if password.empty?
  errors << "Password must be at least 6 characters." if password.length < 6
  errors << "Username already taken." if User.find_by(username: username)

  if errors.any?
    set_flash :error, errors.join(" ")
    @username = username  # keep the entered value
    return erb :"auth/signup"
  end

  user = User.create(
    username: username,
    password_digest: BCrypt::Password.create(password)
  )

  session[:user_id] = user.id
  set_flash :success, "Signup successful. Welcome!"
  redirect "/courses"
end


# login page
get "/login" do
  erb :"auth/login"
end

# deal with login
post "/login" do
  username = params[:username]
  password = params[:password]

  user = User.find_by(username: username)

  if user && BCrypt::Password.new(user.password_digest) == password
    session[:user_id] = user.id
    redirect "/courses"
  else
    set_flash :error, "Invalid username or password."
    @username = username
    return erb :"auth/login"
  end
end

# logout
get "/logout" do
  session.clear
  set_flash :success, "Logged out."
  redirect "/login"
end


############# Helpers ##############

helpers do
  def logged_in?
    !!session[:user_id]
  end

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def set_flash(type, message)
    session[:flash] = { type: type.to_s, message: message }
  end

  # access control
  def require_login
    unless logged_in?
      set_flash :error, "You must be logged in to access that page."
      redirect "/login"
    end
  end
end

############# End Users Routes ##############
