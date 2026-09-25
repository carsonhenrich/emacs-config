I think it's perhaps unsurprising that I, a developer, an administrator, and a student, am a big fan of diagrams. I think it's even less surprising that I like being able to generate diagrams from code.

# Setup PlantUML

```emacs-lisp
(setup (:package plantuml-mode)
  (:nixpkgs "plantuml")
  (:match-file "*.plantuml")
  (:org-babel-lang plantuml "plantuml")
  )

(setup ob-plantuml
  (setopt org-plantuml-exec-mode 'plantuml))
```

## Testing

```plantuml
@startuml

' hide the spot
' hide circle

' avoid problems with angled crows feet
skinparam linetype ortho

entity "User" as e01 {
  *user_id : number <<generated>>
  --
  *name : text
  description : text
}

entity "Card" as e02 {
  *card_id : number <<generated>>
  sync_enabled: boolean
  version: number
  last_sync_version: number
  --
  *user_id : number <<FK>>
  other_details : text
}

entity "CardHistory" as e05 {
  *card_history_id : number <<generated>>
  version : number
  --
  *card_id : number <<FK>>
  other_details : text
}

entity "CardsAccounts" as e04 {
  *id : number <<generated>>
  --
  card_id : number <<FK>>
  account_id : number <<FK>>
  other_details : text
}

entity "Account" as e03 {
  *account_id : number <<generated>>
  --
  user_id : number <<FK>>
  other_details : text
}

entity "Stream" as e06 {
  *id : number <<generated>>
  version: number
  searchingText: string
  --
  owner_id : number <<FK>>
  follower_id : number <<FK>>
  card_id: number <<FK>>
  other_details : text
}
e01 }|..|| e02
e01 }|..|| e03

e02 }|..|| e05

e02 }|..|| e04
e03 }|..|| e04

e02 }|..|| e06
e03 }|..|| e06
@enduml
```

# Setup Dot

```emacs-lisp
(setup (:package graphviz-dot-mode)
  (:nixpkgs "graphviz" "dot-language-server")
  (:match-file "*.dot"
               "*.gv")
  (:org-babel-lang dot "dot" "gv")
  )
```

## Testing

```dot
digraph {
    A -> B
    A -> C
}
```

# Setup Mermaid

```emacs-lisp
(setup (:package mermaid-mode)
  (:nixpkgs "mermaid-cli")
  (:org-babel-lang mermaid "mermaid" "mm")
  (:match-file "*.mermaid")
  )
(setup (:package ob-mermaid))
```

## Testing

```mermaid
graph LR
    A[Square Rect] -- Link text --> B((Circle))
    A --> C(Round Rect)
    B --> D{Rhombus}
    C --> D
```
