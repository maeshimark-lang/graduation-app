class CreateExercisesAndSavedExercises < ActiveRecord::Migration[8.1]
  def change
    create_table :exercises do |t|
      t.string :slug, null: false, index: { unique: true }
      t.string :name, null: false
      t.string :category, null: false
      t.jsonb :guide, null: false
      t.timestamps
    end

    create_table :saved_exercises do |t|
      t.references :exercise, null: false, foreign_key: true
      t.string :owner_digest, null: false, limit: 64
      t.timestamps
      t.index [ :owner_digest, :exercise_id ], unique: true
    end
  end
end
