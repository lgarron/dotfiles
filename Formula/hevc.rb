# frozen_string_literal: true

class Hevc < Formula
  desc "🎞️ Encode a file using HEVC with `hevc_videotoolbox`."
  homepage "https://github.com/lgarron/dotfiles"
  head "https://github.com/lgarron/dotfiles.git", :branch => "main"

  depends_on "node"
  depends_on "lgarron/lgarron/reveal-macos"
  depends_on "ffmpeg"
  depends_on "bun" => [:build]
  # TODO: https://github.com/orgs/Homebrew/discussions/5788
  # depends_on cask: "handbrake"

  def install
    system "./repo-script/build-ts-scripts.ts", "video/hevc", "video/hevcx"

    bin.install "./.temp/bin/hevc" => "hevc"
    generate_completions_from_executable(bin/"hevc", "--completions")
  end
end
