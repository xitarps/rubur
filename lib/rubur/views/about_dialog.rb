# frozen_string_literal: true

module Rubur
  module Views
    # Help > About: what Rubur is, its version, and where to find the project and
    # its author.
    class AboutDialog
      AUTHOR = 'Rodrigo Pimentel Satyro'
      YEAR = 2026
      LICENSE_FILE = File.expand_path('../../../LICENSE', __dir__)
      GITHUB = 'https://github.com/xitarps/rubur'
      LINKEDIN = 'https://www.linkedin.com/in/rodrigopimentelsatyro-xita/'
      LINKEDIN_LABEL = 'LinkedIn: rodrigopimentelsatyro-xita'
      SUMMARY = 'A graphical text editor written in Ruby (GTK 3)'

      def self.run(parent)
        new(parent).run
      end

      def initialize(parent)
        @dialog = Gtk::AboutDialog.new
        @dialog.transient_for = parent
        @dialog.modal = true
        describe
        add_linkedin
      end

      def run
        @dialog.run
        @dialog.destroy
      end

      private

      def describe
        @dialog.program_name = 'Rubur'
        @dialog.version = Rubur::VERSION
        @dialog.comments = "#{SUMMARY}\n\n#{runtime}"
        @dialog.website = GITHUB
        @dialog.website_label = 'GitHub: xitarps/rubur'
        @dialog.logo_icon_name = 'text-editor'
        @dialog.authors = [AUTHOR]
        @dialog.copyright = "Copyright \u00A9 #{YEAR} #{AUTHOR}"
        add_license
      end

      # The MIT license, in full when the LICENSE file is at hand.
      def add_license
        if File.exist?(LICENSE_FILE)
          @dialog.license = File.read(LICENSE_FILE)
          @dialog.wrap_license = true
        else
          @dialog.license_type = :mit_x11
        end
      end

      def runtime
        gtk = %i[get_major_version get_minor_version get_micro_version]
              .map { |part| Gtk.public_send(part) }.join('.')
        "Ruby #{RUBY_VERSION} \u00B7 GTK #{gtk}"
      end

      def add_linkedin
        link = Gtk::LinkButton.new_with_label(LINKEDIN, LINKEDIN_LABEL)
        link.show
        @dialog.content_area.pack_start(link, false, false, 6)
      end
    end
  end
end
