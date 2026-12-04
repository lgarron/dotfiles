# frozen_string_literal: true

class Pushover < Formula
  desc "📯 Sends a notification to Pushover."
  homepage "https://github.com/lgarron/dotfiles"
  head "https://github.com/lgarron/dotfiles.git", :branch => "main"

  depends_on "bun"

  def install
    system "./repo-script/build-ts-scripts.ts", "api/pushover"
    bin.install "./.temp/bin/pushover" => "pushover"
    generate_completions_from_executable(bin/"pushover", "--completions")
  end
end
