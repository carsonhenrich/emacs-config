  - [Setup js-mode](#sec-1)
  - [Setup TypeScript](#sec-2)


# Setup js-mode<a id="sec-1"></a>

```emacs-lisp
(setup js-mode
  (:nixpkgs "typescript-language-server")
  (:match-file "*.js")
  (:org-babel-lang js "js" "javascript")
  (:with-mode js-ts-mode (:mode-remap javascript-mode))
  )
```

```js
console.log("Hello world")
```

# Setup TypeScript<a id="sec-2"></a>

```emacs-lisp
(setup (:package typescript-mode)
  (:match-file "*.ts")
  )

(setup (:package ob-ts-node)
  (:load-after org)
  (:once-loaded (ob-ts-node-setup))
  (:org-babel-lang ts-node "ts" "typescript")
  ;; Recommended to pin `tsconfig.json`
  (:set ob-ts-node-tsconfig "~/.config/ts-node/tsconfig.json")
  )

(setup (:package eglot-typescript-preset)
  ;; These language servers are installed globally for emacs, otherwise should
  ;; install lsp servers as project-local
  (:nixpkgs "typescript-language-server"
                        "rassumfrassum"
                        "eslint")
  (:set eglot-typescript-preset-auto-setup t
                eglot-typescript-preset-lsp-server 'rass
                eglot-typescript-preset-rass-tools '(typescript-language-server eslint)
        eglot-typescript-preset-language-id-overrides
        '((js-mode . "javascript")
          (js-ts-mode . "javascript")
          (jtsx-jsx-mode . "javascriptreact")
          (jtsx-tsx-mode . "typescriptreact")
          (jtsx-typescript-mode . "typescript")
          (tsx-ts-mode . "typescriptreact"))
                )
  )
```

```ts
console.log("Hello world")
```
