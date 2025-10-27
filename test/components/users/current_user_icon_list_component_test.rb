# frozen_string_literal: true

require 'test_helper'

class CurrentUserIconListComponentTest < ViewComponent::TestCase
  fixtures :users, :learning_time_frames

  test 'shows user icons if multiple users have active learning time now' do
    travel_to Time.zone.local(2025, 5, 28, 12, 0, 0) do
      kimura = users(:kimura)
      kensyu = users(:kensyu)

      LearningTimeFramesUser.create!(user: kimura, learning_time_frame_id: 85)
      LearningTimeFramesUser.create!(user: kensyu, learning_time_frame_id: 85)

      users_for_time_slot = User.currently_learning_except(users(:hatsuno))
      render_inline(Users::CurrentUserIconListComponent.new(users: users_for_time_slot))

      assert_selector "img[alt='#{kimura.login_name}']"
      assert_selector "img[alt='#{kensyu.login_name}']"
    end
  end

  test 'excludes current user from the list even when they have active learning time' do
    travel_to Time.zone.local(2025, 5, 28, 12, 0, 0) do
      kimura = users(:kimura)
      kensyu = users(:kensyu)
      current_user = users(:hatsuno)

      LearningTimeFramesUser.create!(user: kimura, learning_time_frame_id: 85)
      LearningTimeFramesUser.create!(user: kensyu, learning_time_frame_id: 85)
      LearningTimeFramesUser.create!(user: current_user, learning_time_frame_id: 85)

      users_for_time_slot = User.currently_learning_except(current_user)
      render_inline(Users::CurrentUserIconListComponent.new(users: users_for_time_slot))

      assert_selector "img[alt='#{kimura.login_name}']"
      assert_selector "img[alt='#{kensyu.login_name}']"
      assert_no_selector "img[alt='#{current_user.login_name}']"
    end
  end
end
