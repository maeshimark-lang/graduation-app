class AddAccountsBookmarksAndDifficulty < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :email, null: false, index: { unique: true }
      t.string :password_digest, null: false
      t.timestamps
    end
    create_table :bookmarks do |t|
      t.references :user, null: false, foreign_key: true
      t.references :exercise, null: false, foreign_key: true
      t.timestamps
      t.index [ :user_id, :exercise_id ], unique: true
    end
    add_column :exercises, :difficulty, :string, default: "初級", null: false
    reversible do |direction|
      direction.up do
        execute "UPDATE exercises SET difficulty = '中級' WHERE slug IN ('barbell-back-squat', 'bench-press', 'deadlift', 'shoulder-press')"
      end
    end
  end
end
