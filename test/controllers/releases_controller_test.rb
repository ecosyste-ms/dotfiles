require 'test_helper'

class ReleasesControllerTest < ActionDispatch::IntegrationTest
  test "release notes preserve GitHub Markdown" do
    markdown = <<~MARKDOWN
      ### Package status

      | Package | Guide |
      | --- | --- |
      | ~~old-name~~ | https://example.org/guide |

      - [x] Published

      First line
      second line

      ```ruby
      puts "ready"
      ```
    MARKDOWN
    project = Project.create!(name: 'Example', url: 'https://example.org/project')
    project.releases.create!(uuid: 'v1', name: 'v1', tag_name: 'v1', published_at: Time.current,
      html_url: 'https://example.org/releases/v1', body: markdown)
    get project_releases_path(project)

    assert_response :success
    assert_select 'h3#package-status a[href="#package-status"]'
    assert_select 'table td del', text: 'old-name'
    assert_select 'table td a[href="https://example.org/guide"]', text: 'https://example.org/guide'
    assert_select 'li input[type="checkbox"][checked]'
    assert_select 'p', text: /First line/ do
      assert_select 'br'
    end
    assert_select 'pre[lang="ruby"] code span'
  end
end
