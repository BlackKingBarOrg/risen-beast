require "redcarpet"

module HtmlFormatting
  extend ActiveSupport::Concern

  class_methods do
    def formats_attributes(*attributes)
      self.formatted_attributes = attributes
      before_save :format_attributes
    end
  end

  included do
    class_attribute :formatted_attributes, default: []
  end

  private

  def format_attributes
    sanitizer = Rails::HTML::SafeListSanitizer.new
    markdown = Redcarpet::Markdown.new(
      Redcarpet::Render::HTML.new(hard_wrap: true),
      autolink: true,
      fenced_code_blocks: true,
      no_intra_emphasis: true,
      tables: true
    )

    self.class.formatted_attributes.each do |attr|
      raw = read_attribute(attr)
      next if raw.blank?

      rendered = markdown.render(raw)
      write_attribute("#{attr}_html", sanitizer.sanitize(rendered))
    end
  end
end
