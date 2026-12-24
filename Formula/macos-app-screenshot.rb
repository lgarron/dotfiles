# frozen_string_literal: true

class MacosAppScreenshot < Formula
  desc "📸 Take a screenshot saved in an app-specific folder."
  homepage "https://github.com/lgarron/dotfiles"
  head "https://github.com/lgarron/dotfiles.git", :branch => "main"

  depends_on "bun"
  depends_on "lgarron/lgarron/reveal-macos"

  def install
    system "./repo-script/build-ts-scripts.ts", "macos/macos-app-screenshot"
    bin.install "./.temp/bin/macos-app-screenshot" => "macos-app-screenshot"
    generate_completions_from_executable(bin/"macos-app-screenshot", "--completions")
  end
end
