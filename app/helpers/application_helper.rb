module ApplicationHelper
  def status_badge_color(status)
    case status
    when "pending"
      "warning"
    when "processing"
      "info"
    when "completed"
      "success"
    when "failed"
      "danger"
    else
      "secondary"
    end
  end

  def available_parser_classes
    parser_files = Dir[Rails.root.join("app/services/parsers/*_parser.rb")]
    parser_classes = []

    parser_files.each do |file|
      filename = File.basename(file, ".rb")
      class_name = filename.classify

      begin
        full_class_name = "Parsers::#{class_name}"
        klass = full_class_name.constantize
        if klass < Parsers::BaseParser && klass != Parsers::BaseParser
          parser_classes << [ full_class_name, full_class_name ]
        end
      rescue NameError, LoadError
        # Ignora classes que não podem ser carregadas
      end
    end

    parser_classes.sort
  end
end
