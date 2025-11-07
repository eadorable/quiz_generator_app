class AddGermanFieldsToQuizQuestions < ActiveRecord::Migration[8.1]
  def change
    add_column :quiz_questions, :question_de, :string
    add_column :quiz_questions, :answer_de, :string
  end
end
