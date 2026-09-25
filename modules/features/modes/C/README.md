
# Setup C/C++

```emacs-lisp
(setup c-mode
  (:nixpkgs "clang-tools" "gdb" "glibc")
  (:match-file "*.c"
               "*.cpp")
  (:org-babel-lang C "C" "c")
  (:bind c-mode-base-map "TAB" #'completion-at-point))
(setup c-ts-mode (:mode-remap c-mode))
```

## Testing

```C
#include <stdio.h>

int main(){
  printf("hello there");
  return 0;
}
```
