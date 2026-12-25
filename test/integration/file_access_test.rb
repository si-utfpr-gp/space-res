require "test_helper"

# Active Storage adds its own routes, which Rails leaves open to anyone.
class FileAccessTest < ActionDispatch::IntegrationTest
  test "only signed in users upload files" do
    assert_no_difference "ActiveStorage::Blob.count" do
      upload_file
    end
    assert_redirected_to new_session_path

    sign_in create(:user)
    assert_difference "ActiveStorage::Blob.count", 1 do
      upload_file
    end
    assert_response :success
  end

  test "only signed in users open files, even with the link" do
    blob = ActiveStorage::Blob.create_and_upload!(io: StringIO.new("abc"), filename: "a.txt")
    link = rails_blob_path(blob)
    disk_link = ActiveStorage::Current.set(url_options: { host: "www.example.com" }) { blob.url }

    [ link, disk_link ].each do |url|
      get url
      assert_redirected_to new_session_path
    end

    sign_in create(:user)
    get link
    follow_redirect!
    assert_equal "abc", response.body
  end

  private

    def upload_file
      blob = { filename: "a.txt", byte_size: 3, checksum: Digest::MD5.base64digest("abc"), content_type: "text/plain" }
      post rails_direct_uploads_path, params: { blob: blob }, as: :json
    end
end
