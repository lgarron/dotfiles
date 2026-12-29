# frozen_string_literal: true

class Dev < Formula
  desc "📦 Dev container."
  homepage "https://github.com/lgarron/dotfiles"
  head "https://github.com/lgarron/dotfiles.git", :branch => "main"

  depends_on "bun"

  def install
    system "./repo-script/build-ts-scripts.ts", "containers/dev"
    bin.install "./.temp/bin/dev" => "dev"
    generate_completions_from_executable(bin/"dev", "--completions")
  end
end
