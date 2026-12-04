class Hopwire < Formula
  desc "Record, share and replay the HTTP traffic of your local services"
  homepage "https://hopwire.to"
  url "https://registry.npmjs.org/hopwire/-/hopwire-0.9.0.tgz"
  sha256 "6a9e8f792c5475705096f94b4a66b37d6e8ef4ac78a15b14003f7a5017c93f00"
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
