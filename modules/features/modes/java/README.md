
# Setup Java

I generally refuse to use java unless absolutely necessary, and even then I'll be trying to use Kotlin.

```emacs-lisp
(setup java-mode
  (:nixpkgs "temurin-bin"
            "jdt-language-server" )
  (:org-babel-lang java "java")
  (:eglot-server "jdtls" :initializationOptions
                 (:bundles ["/PATH/TO/java-debug/com.microsoft.java.debug.plugin/target/com.microsoft.java.debug.plugin-VERSION.jar"])))
(setup java-ts-mode (:mode-remap java-mode))
```

## Testing

```java
class Main {
    public static void main(String[] args){
        System.out.println("Hello, World!");
    }
}
```

# Setup Kotlin

```emacs-lisp
(setup (:package kotlin-mode
                 ob-kotlin)
  (:nixpkgs "kotlin"
            "kotlin-language-server"
            "ktlint"
            "ktfmt")
  (:org-babel-lang kotlin "kt" "kotlin")
  )
;;(setup kotlin-ts-mode (:mode-remap kotlin-mode))
```

## Texting

```kotlin
fun main() {
        print("Hello, World!")
}
```
