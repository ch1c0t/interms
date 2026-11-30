module CleanupStartupPaths
  private def cleanup_startup_paths : Nil
    @startup_paths.each do |path|
      if Dir.exists?(path)
        [".zshenv", ".zshrc"].each do |name|
          child = File.join(path, name)
          File.delete(child) if File.file?(child)
        end
        Dir.delete(path)
      elsif File.exists?(path)
        File.delete(path)
      end
    rescue
      # Session teardown must not be blocked by temporary startup-file cleanup.
    end
    @startup_paths.clear
  end
end
