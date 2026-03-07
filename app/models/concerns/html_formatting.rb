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
    self.class.formatted_attributes.each do |attr|
      raw = read_attribute(attr)
      next if raw.blank?
      rendered = RedCloth.new(raw, [:hard_breaks]).to_html
      write_attribute("#{attr}_html", sanitizer.sanitize(rendered))
    end
  end
end
