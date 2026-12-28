# frozen_string_literal: true

module Rubur
  module Models
    # The open documents and the folder shown in the sidebar.
    class Workspace
      include Rubur::Observable

      attr_reader :documents, :root

      def initialize
        @documents = []
        @root = nil
      end

      def new_document = register(Document.new)

      # Opens a file, reusing the document if it is already open.
      def open_file(path)
        full = File.expand_path(path)
        existing = @documents.find { |doc| doc.path == full }
        existing ? focus(existing) : register(Document.open(full))
      end

      def open_folder(path)
        @root = File.expand_path(path)
        emit(:folder_opened, @root)
      end

      def close(document)
        @documents.delete(document)
        emit(:closed, document)
      end

      # The open documents of the file +path+, or of any file inside that folder.
      def documents_under(path)
        @documents.select do |doc|
          doc.path && (doc.path == path || doc.path.start_with?("#{path}/"))
        end
      end

      def modified_documents = @documents.select(&:modified?)

      private

      def focus(document)
        emit(:focused, document)
        document
      end

      def register(document)
        @documents << document
        emit(:opened, document)
        document
      end
    end
  end
end
