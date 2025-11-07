
require "prawn"

class QuizGenerator
  # lang can be :en, :de, or :bilingual
  def initialize(num_versions, lang: :bilingual)
    @num_versions = num_versions
    @lang = lang
  end

  def generate
    output_dir = Rails.root.join("public/quizzes")
    Dir.mkdir(output_dir) unless Dir.exist?(output_dir)

    font_path = Rails.root.join("app/assets/fonts/DejaVuSans.ttf")

    @num_versions.times do |i|
      questions = QuizQuestion.order(Arel.sql("RANDOM()")).limit(15)
      filename = case @lang
                 when :en then "quiz_#{i + 1}_english.pdf"
                 when :de then "quiz_#{i + 1}_german.pdf"
                 else "quiz_#{i + 1}_bilingual.pdf"
                 end
      pdf_path = output_dir.join(filename)

      Prawn::Document.generate(pdf_path, page_size: "A4") do |pdf|
        pdf.font_families.update("DejaVu" => { normal: font_path })
        pdf.font("DejaVu")

        # Title
        title = case @lang
                when :en then "🧮 Mathematics Quiz"
                when :de then "🧮 Mathematik Quiz"
                else "🧮 Mathematics / Mathematik Quiz"
                end
        subtitle = case @lang
                   when :en then "Grade 2 – Berlin"
                   when :de then "Klasse 2 – Berlin"
                   else "Grade 2 / Klasse 2 – Berlin"
                   end

        pdf.text title, size: 20
        pdf.move_down 5
        pdf.text subtitle, size: 12
        pdf.move_down 10
        pdf.text "Version #{i + 1}", size: 10
        pdf.stroke_horizontal_rule
        pdf.move_down 20

        # Questions
        questions.each_with_index do |q, idx|
          q_text, q_text_de = sanitize_question(q.question), sanitize_question(q.question_de)

          case @lang
          when :en
            pdf.text "#{idx + 1}. #{q_text}", size: 11
          when :de
            pdf.text "#{idx + 1}. #{q_text_de}", size: 11
          else
            pdf.text "#{idx + 1}. #{q_text}", size: 11
            pdf.text "   #{q_text_de}", size: 10
          end

          pdf.move_down 5
          pdf.text "Answer / Antwort: ____________________________", size: 10
          pdf.move_down 12
        end

        # Answer key on a new page
        pdf.start_new_page
        pdf.text "✅ Answer Key", size: 16
        pdf.move_down 10

        questions.each_with_index do |q, idx|
          a_text, a_text_de = sanitize_question(q.answer), sanitize_question(q.answer_de)

          case @lang
          when :en then pdf.text "#{idx + 1}. #{a_text}"
          when :de then pdf.text "#{idx + 1}. #{a_text_de}"
          else pdf.text "#{idx + 1}. #{a_text} / #{a_text_de}"
          end
          pdf.move_down 5
        end
      end

      puts "✅ Created: #{pdf_path}"
    end
  end

  private

  # Replace unsupported emojis with safe Unicode characters
  def sanitize_question(text)
    return "" if text.nil?
    text.gsub("🔵", "O").gsub("🔺", "△")
  end
end
