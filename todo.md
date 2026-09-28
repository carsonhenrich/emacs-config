- [Phase 1: Extract the base layer into features](#sec-1)
  - [Split `Lib` + keymaps into `features/base/` (keymaps / directories / utilities)](#sec-1-1)
  - [Tag `ch/…` prefix maps `:early:` so they precede the central README](#sec-1-2)
  - [Wire `emacsConfigs.default` to include `base` features before `modes`](#sec-1-3)
  - [Install `setup` / `once` / `bind` via `<features/lib/setup>`](#sec-1-4)
- [Phase 1b: finish the base layer](#sec-2)
  - [Verify tangle order via `project-nix-chk` + `nix run` (maps defined before first use)](#sec-2-1)
  - [Include completion stack (`corfu`, `vertico`, `orderless`, `marginalia`, `embark`, `consult`)](#sec-2-2)
  - [Move `Package Management` out of the central README into base](#sec-2-3)
- [Phase 1c: personal-only config -> `ch`](#sec-3)
  - [Move `User Information` (`user-full-name`, `user-mail-address`) into `ch`](#sec-3-1)
  - [Move `Authsource` & :@secrets: into `ch`](#sec-3-2)
- [Phase 2: Extract the central README into features](#sec-4)
  - [`Tools` -> `features/tools/` (browse-url, calc, eww, flymake, jinx, dape, repl-toggle, git-gutter, erc, &#x2026;)](#sec-4-1)
  - [`UI` -> `features/ui/` (avy, ace-window, modeline, theme, yequake, &#x2026;)](#sec-4-2)
  - [Communication -> `ement` (:@matrix:), IRC](#sec-4-3)
- [Phase 3: Feature prerequisite system](#sec-5)
  - [Design README/feature prerequisite declaration](#sec-5-1)
  - [Implement build-time behavior: error / warn / ignore / auto-include / auto-exclude](#sec-5-2)
  - [Make `setup` / `once` / `bind` declared prerequisites (retire implicit assumption)](#sec-5-3)
- [Phase 4: Hardening](#sec-6)
  - [Add a "base only" and "all features" reference composition](#sec-6-1)
  - [Wire tangle/prerequisite checks into `project-nix-chk`](#sec-6-2)
- [Phase 5: Upgrade den (breaking changes)](#sec-7)
  - [Migrate `provides` indirection to direct nesting before bumping `den`](#sec-7-1)

created: <span class="timestamp-wrapper"><span class="timestamp">[2026-06-23 Tue 08:56]</span></span>

# DONE Phase 1: Extract the base layer into features<a id="sec-1"></a>

## DONE Split `Lib` + keymaps into `features/base/` (keymaps / directories / utilities)<a id="sec-1-1"></a>

## DONE Tag `ch/…` prefix maps `:early:` so they precede the central README<a id="sec-1-2"></a>

## DONE Wire `emacsConfigs.default` to include `base` features before `modes`<a id="sec-1-3"></a>

## DONE Install `setup` / `once` / `bind` via `<features/lib/setup>`<a id="sec-1-4"></a>

# TODO Phase 1b: finish the base layer<a id="sec-2"></a>

## TODO Verify tangle order via `project-nix-chk` + `nix run` (maps defined before first use)<a id="sec-2-1"></a>

## TODO Include completion stack (`corfu`, `vertico`, `orderless`, `marginalia`, `embark`, `consult`)<a id="sec-2-2"></a>

## TODO Move `Package Management` out of the central README into base<a id="sec-2-3"></a>

# TODO Phase 1c: personal-only config -> `ch`<a id="sec-3"></a>

## TODO Move `User Information` (`user-full-name`, `user-mail-address`) into `ch`<a id="sec-3-1"></a>

## TODO Move `Authsource` & :@secrets: into `ch`<a id="sec-3-2"></a>

# TODO Phase 2: Extract the central README into features<a id="sec-4"></a>

## TODO `Tools` -> `features/tools/` (browse-url, calc, eww, flymake, jinx, dape, repl-toggle, git-gutter, erc, &#x2026;)<a id="sec-4-1"></a>

## TODO `UI` -> `features/ui/` (avy, ace-window, modeline, theme, yequake, &#x2026;)<a id="sec-4-2"></a>

## TODO Communication -> `ement` (:@matrix:), IRC<a id="sec-4-3"></a>

# TODO Phase 3: Feature prerequisite system<a id="sec-5"></a>

## TODO Design README/feature prerequisite declaration<a id="sec-5-1"></a>

## TODO Implement build-time behavior: error / warn / ignore / auto-include / auto-exclude<a id="sec-5-2"></a>

## TODO Make `setup` / `once` / `bind` declared prerequisites (retire implicit assumption)<a id="sec-5-3"></a>

# TODO Phase 4: Hardening<a id="sec-6"></a>

## TODO Add a "base only" and "all features" reference composition<a id="sec-6-1"></a>

## TODO Wire tangle/prerequisite checks into `project-nix-chk`<a id="sec-6-2"></a>

# TODO Phase 5: Upgrade den (breaking changes)<a id="sec-7"></a>

## TODO Migrate `provides` indirection to direct nesting before bumping `den`<a id="sec-7-1"></a>
