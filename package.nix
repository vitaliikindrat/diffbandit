{
  lib,
  rustPlatform,
  installShellFiles,
  git,
  rev ? null,
}:
let
  manifest = lib.importTOML ./Cargo.toml;
in
rustPlatform.buildRustPackage {
  pname = "diffbandit";
  version = manifest.workspace.package.version + lib.optionalString (rev != null) "-${rev}";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./Cargo.toml
      ./Cargo.lock
      ./README.md
      ./LICENSE
      ./bindings
      ./crates
    ];
  };

  cargoLock.lockFile = ./Cargo.lock;

  # Only the TUI; the workspace also holds the FFI library for diffbandit.nvim.
  cargoBuildFlags = [
    "--package"
    "diffbandit"
  ];
  cargoTestFlags = [
    "--package"
    "diffbandit"
  ];

  nativeBuildInputs = [ installShellFiles ];
  # The suite drives real repositories.
  nativeCheckInputs = [ git ];
  # Its mock `gh` is a `#!/usr/bin/env bash` script, and the build sandbox
  # has no /usr/bin/env.
  checkFlags = [
    "--skip=app::tests::pr_browser_review_scopes_threads_ci_logs_and_atomic_submit"
  ];

  postInstall = ''
    ln -s diffbandit $out/bin/git-diffbandit
    installShellCompletion --cmd diffbandit \
      --bash crates/diffbandit-tui/completions/diffbandit.bash \
      --fish crates/diffbandit-tui/completions/diffbandit.fish \
      --zsh crates/diffbandit-tui/completions/_diffbandit
  '';

  meta = {
    description = "Terminal diff, 3-way merge and Git / Jujutsu / Mercurial workbench";
    homepage = "https://github.com/CoreyKaylor/diffbandit";
    license = lib.licenses.asl20;
    mainProgram = "diffbandit";
    platforms = lib.platforms.unix;
  };
}
