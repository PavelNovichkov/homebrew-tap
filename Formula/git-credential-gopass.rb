class GitCredentialGopass < Formula
  desc "Git credential helper that stores credentials in gopass"
  homepage "https://github.com/gopasspw/git-credential-gopass"
  url "https://github.com/gopasspw/git-credential-gopass/archive/refs/tags/v1.18.2.tar.gz"
  sha256 "03d7e0d294be9ac48d5ba2e90256a53953d49da3458d7cc3648875c36625d930"
  license "MIT"
  head "https://github.com/gopasspw/git-credential-gopass.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/pavelnovichkov/tap"
    manifest_sha256 "029502fc8de2977951c3969e004d40b8316ed5674edf522e8883d1da8fbc4775"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "280c230c45bfd02cae7c3f9be52fcec7bb5ba4440f7f79da5489f4681bb4c791"
    sha256 cellar: :any,                 x86_64_linux: "415f0bdee57541ce9e1a30f1bcb1a454b2fc6c783f4175052c1129cb483390f5"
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
