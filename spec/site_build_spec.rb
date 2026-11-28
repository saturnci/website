require_relative '../lib/site_build'
require_relative '../lib/site_source'

RSpec.describe SiteBuild do
  describe "#render_page" do
    let!(:site_build) { SiteBuild.new(SiteSource.new('src'), 'public') }

    context "when the page has a page title" do
      let!(:page) { { frontmatter: { 'page_title' => 'Test Page' }, content: '' } }
      let!(:rendered_page) { site_build.render_page(page, '<title><%= page_title %></title>', [page]) }

      it "puts the page title in the layout's title tag" do
        expect(rendered_page).to include('<title>Test Page</title>')
      end
    end

    context "when the page has its own social preview description" do
      let!(:page) { { frontmatter: {}, content: '' } }
      let!(:rendered_page) { site_build.render_page(page, '<%= og_description %>', [page], og_description: "Custom description") }

      it "uses it in the social preview" do
        expect(rendered_page).to include("Custom description")
      end
    end

    context "when the page has no social preview description" do
      let!(:page) { { frontmatter: {}, content: '' } }
      let!(:rendered_page) { site_build.render_page(page, '<%= og_description %>', [page]) }

      it "falls back to the site-wide description" do
        expect(rendered_page).to include(SiteBuild::DEFAULT_OG_DESCRIPTION)
      end
    end
  end

  describe "#decorate_blog_post_content" do
    context "when given a blog post's content" do
      let!(:blog_post_content) { "<h1>Test Post</h1>\n  <div class=\"page-content\">\n  </div>\n</div>" }
      let!(:decorated_content) { SiteBuild.new(SiteSource.new('src'), 'public').decorate_blog_post_content(blog_post_content) }

      it "appends an author blurb" do
        expect(decorated_content).to include('class="author-blurb"')
      end
    end
  end
end
