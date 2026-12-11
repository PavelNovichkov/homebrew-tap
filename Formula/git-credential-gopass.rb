class GitCredentialGopass < Formula
  desc "Git credential helper that stores credentials in gopass"
  homepage "https://github.com/gopasspw/git-credential-gopass"
  url "https://github.com/gopasspw/git-credential-gopass/archive/refs/tags/v1.17.8.tar.gz"
  sha256 "ecb57184903d5d33bf64d8ef6d562f38a48e71b2bc641fb2d60e7572dbe592e8"
  license "MIT"
  head "https://github.com/gopasspw/git-credential-gopass.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/pavelnovichkov/tap"
    manifest_sha256 "3e6410d25d15e7f9460b122c22674ffbb590d2cae9721d87aa7730a0e24890f3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "5ee606f65dcdbb6fe304f0bf08cc0ed31ab737713a1142c129da8dfb17267ce2"
    sha256 cellar: :any,                 x86_64_linux: "ceca3af02bea2824066669cdf0227d95ffd6a4f14a42bf513e998ec4652cdb82"
  end

  depends_on "go" => :build
  depends_on "gopass"

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
    (testpath/"batch.gpg").write <<~GPG
      Key-Type: RSA
      Name-Real: Testing
      Name-Email: testing@foo.bar
      %no-protection
      %transient-key
      %commit
    GPG

    begin
      system formula_opt_bin("gnupg")/"gpg", "--batch", "--gen-key", "batch.gpg"
      system formula_opt_bin("gopass")/"gopass", "init", "--path", testpath/"store", "testing@foo.bar"

      pipe_output("#{bin}/git-credential-gopass store", <<~EOS, 0)
        protocol=https
        host=example.com
        username=user
        password=secret
      EOS
      credential = pipe_output("#{bin}/git-credential-gopass get", <<~EOS, 0)
        protocol=https
        host=example.com
      EOS
    ensure
      system formula_opt_bin("gnupg")/"gpgconf", "--kill", "gpg-agent"
    end

    assert_match "password=secret", credential
  end
end
