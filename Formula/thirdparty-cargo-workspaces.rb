# frozen_string_literal: true

class ThirdpartyCargoWorkspaces < Formula
  desc "🛠️ `cargo-workspaces` crate"
  homepage "https://github.com/pksunkara/cargo-workspaces"
  url "https://github.com/pksunkara/cargo-workspaces/archive/41657116ce4648a7e1a537a5907adf7ed26f1023.zip"
  sha256 "315464a3aee2098d3afe9c7b9ff6a8cc91fad7453b8a567a18e00b9718de03d1"
  version "41657116ce4648a7e1a537a5907adf7ed26f1023"
  head "https://github.com/pksunkara/cargo-workspaces.git", :branch => "main"

  depends_on "rust" => :build

  def fetch
    cd "./cargo-workspaces" do
      system "cargo", "fetch", *std_cargo_fetch_args()
    end
  end

  def install
    cd "./cargo-workspaces" do
      system "cargo", "install", *std_cargo_args()
    end
  end
end
