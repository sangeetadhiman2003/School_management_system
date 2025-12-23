Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      post '/signup', to: 'users#create'
      post '/signin', to: 'auth#login'
      delete '/signout', to: 'auth#logout'
      post '/reset_password', to: 'auth#reset_password'

      resources :schools do
        member do
          get :school_course_list
          get :student_enrollment_request_list
          get :school_batch_list
          get :student_list
        end
      end
      resources :courses
      resources :batches do
        member do
          get :show_student_list
        end
      end
      resources :enrollments, only: [:create, :update, :index]
      resources :students do
        collection do
          post :student_requests_enrollment
          get :classmates_list
          get :batch_list
        end
      end
    end
  end
end
