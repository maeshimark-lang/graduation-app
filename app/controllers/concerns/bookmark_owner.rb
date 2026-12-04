module BookmarkOwner
  private

  def bookmark_owner_digest
    token = session[:bookmark_token] ||= SecureRandom.hex(32)
    Digest::SHA256.hexdigest(token)
  end

  def browser_bookmarks
    SavedExercise.where(owner_digest: bookmark_owner_digest)
  end
end
