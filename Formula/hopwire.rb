class Hopwire < Formula
  desc "Record, share and replay the HTTP traffic of your local services"
  homepage "https://hopwire.to"
  url "https://registry.npmjs.org/hopwire/-/hopwire-0.11.1.tgz"
  sha256 "f92f79dc328150a299c2b76b0861ab8408a33155a06ac4ad60726d3f9954b617"
  license "Apache-2.0"

  livecheck do
    url "https://registry.npmjs.org/hopwire/latest"
    strategy :json do |json|
      json["version"]
    end
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # The P2P libraries ship prebuilt native addons for every platform; keep this one's only.
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    libexec.glob("lib/node_modules/hopwire/node_modules/**/prebuilds/*").each do |dir|
      rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hopwire --version")
  end
end
