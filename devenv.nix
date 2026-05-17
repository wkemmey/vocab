{ pkgs, lib, ... }:

{
  # Rust development environment for a local-network web project
  # Stack: axum + sqlite (via sqlx or rusqlite)

  languages.rust = {
    enable = true;
    channel = "stable";
  };

  packages = with pkgs; [
    # build tools
    cargo-watch      # watch for changes and rebuild
    cargo-edit       # cargo add, cargo rm, cargo upgrade commands
    cargo-outdated   # check for outdated dependencies
    cargo-audit      # security vulnerability scanner
    cargo-expand     # expand macros

    # testing
    cargo-nextest    # better test runner
    cargo-tarpaulin  # code coverage

    # database tools
    sqlite           # sqlite CLI
    sqlitebrowser    # GUI browser for sqlite databases

    # background checker / dev runner
    bacon
  ];

  # git hooks for code quality
  git-hooks.hooks = {
    clippy.enable = true;
    rustfmt.enable = true;
  };

  # environment variables
  env = {
    RUST_BACKTRACE = "1";
  };

  # scripts for common tasks
  scripts = {
    # run the server, restarting on file changes
    dev.exec = "cargo watch -x run";

    # run tests on file changes
    test-watch.exec = "cargo watch -x test";

    # run with full backtrace
    run-debug.exec = "RUST_BACKTRACE=full cargo run";

    # check everything (fmt, clippy, tests, security)
    check-all.exec = ''
      cargo fmt --check &&
      cargo clippy -- -D warnings &&
      cargo nextest run &&
      cargo audit
    '';
  };
}
