- [Setup [js-mode](https://www.emacswiki.org/emacs/JavaScriptMode)](#sec-1)
- [Setup [typescript-mode](https://github.com/emacs-typescript/typescript.el)](#sec-2)
- [Setup [mwolson/eglot-typescript-preset: Configure TypeScript LSP support for Emacs using Eglot](https://github.com/mwolson/eglot-typescript-preset)](#sec-3)
- [Setup [ob-typescript](https://github.com/lurdan/ob-typescript)](#sec-4)
  - [Examples](#sec-4-1)
    - [Execute with node.js](#sec-4-1-1)
    - [Transpile](#sec-4-1-2)


# Setup [js-mode](https://www.emacswiki.org/emacs/JavaScriptMode)<a id="sec-1"></a>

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

# Setup [typescript-mode](https://github.com/emacs-typescript/typescript.el)<a id="sec-2"></a>

```emacs-lisp
(setup (:package typescript-mode)
  (:match-file "*.ts")
  )
```

# Setup [mwolson/eglot-typescript-preset: Configure TypeScript LSP support for Emacs using Eglot](https://github.com/mwolson/eglot-typescript-preset)<a id="sec-3"></a>

```emacs-lisp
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

# Setup [ob-typescript](https://github.com/lurdan/ob-typescript)<a id="sec-4"></a>

```emacs-lisp
(setup (:package ob-typescript)
  (:nixpkgs "typescript" "nodejs")
  (:load-after org)
  (:with-mode typescript-mode
        (:org-babel-lang typescript "ts" "typescript"))
  )
```

## Examples<a id="sec-4-1"></a>

### Execute with node.js<a id="sec-4-1-1"></a>

```typescript
module Greeting {
        export class Hello {
                constructor(private text : string) {
                }
                say() :void{
                        console.log(`${this.text}, ${x}, ${y}`);
                }
        }
}

var hello : Greeting.Hello = new Greeting.Hello("Hello, World!");
hello.say();
```

### Transpile<a id="sec-4-1-2"></a>

You can see transpile results by specifying ":wrap src js" header argument.

```typescript
module Greeting {
        export class Hello {
                constructor(private text : string) {
                }
                say() :void{
                        console.log(this.text);
                }
        }
}

var hello : Greeting.Hello = new Greeting.Hello("Hello, World!");
hello.say();
```
