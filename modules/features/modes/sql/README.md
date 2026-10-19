Okay I know this file is called SQL and well technically these are all Structured Query Languages.

# DuckDB

```emacs-lisp
(setup (:package ob-duckdb)
  (:nixpkgs "duckdb")
  (:with-mode sql-mode (:org-babel-lang duckdb "duckdb"))
  )
```

# GraphQL

[davazp/graphql-mode](https://github.com/davazp/graphql-mode)

```emacs-lisp
(setup (:package graphql-mode ob-graphql))
```

# SQL

## Eglot-SQLS

```emacs-lisp
;; Define custom implementations for sqls
(defgroup eglot-sqls nil
  "Eglot Support for SQLS"
  :link '(url-link "https://github.com/sqls-server/sqls")
  :group 'languages
  )

(defcustom eglot-sqls-server-command '("sqls")
  "Command used for calling sqls."
  :type '(repeat (string))
  :group 'eglot-sqls)

(defcustom eglot-sqls-results-buffer "*sqls-results*"
  "Name used for display results from calls to sqls."
  :type 'string
  :group 'eglot-sqls)

(defvar eglot-ignored-server-capabilites)
(defvar eglot-server-programs)
(declare-function eglot-ensure "eglot" ())

(defun eglot-sqls-setup ()
  "Configure eglot for sqls."
  (require 'eglot)
  (add-to-list 'eglot-server-programs `((sql-mode :language-id "sql") . (eglot-sqls-server . ,eglot-sqls-server-command))))

(once "eglot"
  (defclass eglot-sqls-server (eglot-lsp-server) ()
    :documentation "SQL's Language Server"
    :group 'eglot-sqls)

  (cl-defgeneric eglot-workspace-configuration-function ((server eglot-lsp-server))
    "eglot workspace config, to be overridden for custom server types."
    ())
  (setopt eglot-workspace-configuration #'eglot-workspace-configuration-function)

  (cl-defmethod eglot-workspace-configuration-function ((server eglot-sqls-server))
    "Custom workspace options for the server."
    `(:sqls
      (:connections
       [,@(mapcar
           ;; Use =sql-connections-alist= to populate connections, prioritzing(placing first in the connection list) the current sqli connection if there is one
           (lambda (item)
             (let-alist (cdr item)
               `((proto . "tcp")
                 (driver . ,.sql-driver.0)
                 (host . ,.sql-server.0)
                 (port . ,.sql-port.0)
                 (user . ,.sql-user.0)
                 (passwd . ,.sql-password.0)
                 (dbName . ,.sql-database.0)
                 (params . ((sslmode . "require")))
                 )))
           (if-let*
               ((sql-connection-val (assoc sql-connection sql-connection-alist))
                (connections (append (sql-connection . sql-connection-val)(assoc-delete-all sql-connection sql-connection-alist)))
                )
               connections
             sql-connection-alist
             )
           )])
      )
    )

  (defun eglot-sqls-display-results (res)
        (let ((buffer (generate-new-buffer eglot-sqls-results-buffer))
                  (res (org-fontify-like-in-org-mode res)))
          (with-current-buffer buffer
                (eglot--apply-text-edits `[
                                   (:range
                                                                        (:start
                                                                         (:line 0 :character 0)
                                                                         :end
                                                                         (:line 0 :character 0))
                                                                        :newText ,res)
                                   ]
                                                                 )
                (setq buffer-read-only 't
                          display-line-numbers 't
                          )
                (toggle-truncate-lines 1)
                (special-mode)
                (beginning-of-buffer)
                (pop-to-buffer eglot-sqls-results-buffer)
                )))

  (defun eglot-sqls-showCommand (server action)
    "Handler for show... commands for sqls"
    (let* ((res (jsonrpc-request server :workspace/executeCommand
                                 `(:command ,(plist-get action :command) :arguments ,(plist-get action :arguments)
                                            :timeout 0.5 )))

           )
      (eglot-sqls-display-results res)
      ))

  (defun eglot-sqls-executeQuery (server action)
    "Handler for executeQuery command for sqls."
    "For executeQuery."
    ;; (ignore-errors
    (let* ((beg (eglot--pos-to-lsp-position (if (use-region-p) (region-beginning) (point-min))))
           (end (eglot--pos-to-lsp-position (if (use-region-p) (region-end) (point-max))))
           (res (jsonrpc-request server :workspace/executeCommand
                                 `(:command ,(plist-get action :command) :arguments ,(plist-get action :arguments)
                                            :timeout 0.5 :range (:start ,beg :end ,end))))
           )
      (eglot-sqls-display-results res)
      )
    )

  (defun eglot-sqls-switchConnections (server action)
    "Handler for switchConnections command for sqls."
    (let* ((res (eglot--request server :workspace/executeCommand
                                `(:command "showConnections" :timeout 0.5)))
           (menu-items (split-string res "\n"))
           (menu `("Eglot code actions:" ("dummy" ,@menu-items)))
           (connection (if (listp last-nonmenu-event)
                           (x-popup-menu last-nonmenu-event menu)
                         (completing-read "[eglot] Pick a Connection: "
                                          menu-items nil t
                                          nil nil (car menu-items))
                         ))
           (connectionIdx (car (s-match (rx bos (group (+ (any digit)) ) ) connection)))
           )
      (eglot--request server :workspace/executeCommand
                      `(:command "switchConnections" :arguments [,connectionIdx] :timeout 0.5))
      ))

  (defun eglot-sqls-switchDatabase (server action)
    "Handler for switchDatabase command for sqls."
    (let* ((res (eglot--request server :workspace/executeCommand
                                `(:command "showDatabases" :timeout 0.5)))
           (menu-items (split-string res "\n"))
           (menu `("Eglot code actions:" ("dummy" ,@menu-items)))
           (db (if (listp last-nonmenu-event)
                   (x-popup-menu last-nonmenu-event menu)
                 (completing-read "[eglot] Pick an database: "
                                  menu-items nil t
                                  nil nil (car menu-items))
                 ))
           )
      (eglot--request server :workspace/executeCommand
                      `(:command "switchDatabase" :arguments [,db] :timeout 0.5))
      ))

  (cl-defmethod eglot-execute ((server eglot-sqls-server) action)
    "Method for sqls actions that passes each command to a handler."
    (pcase (plist-get action :command)
      ("executeQuery" (eglot-sqls-executeQuery server action))
      ("switchConnections" (eglot-sqls-switchConnections server action))
      ("switchDatabase" (eglot-sqls-switchDatabase server action))
      ("showTables" (eglot-sqls-showCommand server action))
      ("showConnections" (eglot-sqls-showCommand server action))
      ("showDatabases" (eglot-sqls-showCommand server action))
      ("showSchemas" (eglot-sqls-switchDatabase server action))
      (_ (message (eglot--format "SQLS Action: \"%s\" is not yet implemented" (plist-get action :title)))
         )
      )
    )
  ;; (-defmethod eglot-execute
  ;;   ((server eglot-sqls-server) (_cmd (eql switchDatabase)) arguments)
  ;;   "For switchDatabase."


  )
```

## Setup Sql-mode

```emacs-lisp
(setup sql
  (:nixpkgs "sqls")
  (:require-incrementally)
  (:match-file "*.sql")
  (:org-babel-lang sql "sql")
  (:set sql-product 'postgres
        (append display-buffer-alist)
        '("\\*sqls\\*"
          (display-buffer-reuse-window display-buffer-at-bottom)
          (reusable-frames . visible)
          (window-height . 0.3)))
  (:once-loaded
    (eglot-sqls-setup)
        (:bind "C-c C-t" #'sql-list-table
           "C-c ." #'sql-product-interactive)
    (:set (append* sql-connection-alist)
          (mapcar (lambda (label)
                    (let ((item (secrets-get-attributes "Secrets" label)))
                      `(,label (sql-driver ,(alist-get :db_driver item))
                               (sql-product ',(intern (alist-get :db_product item)))
                               (sql-port ,(string-to-number (alist-get :db_port item)))
                               (sql-server ,(alist-get :db_host item))
                               (sql-user ,(alist-get :db_username item))
                               (sql-password ,(alist-get :db_password item))
                               (sql-database ,(alist-get :db_database item)))))
                  (split-string (get-secret-attr "EMACS_DB_CONNECTION_LABELS" :Notes))
                  ))
    (:once "eglot"
      (:set
       eglot-sync-connect t
       eglot-connect-timeout 30
       )
      )
    )
  )

(setup (:package sql-indent)
  (:hook 'sql-mode-hook #'sqlind-minor-mode))

;; WARN: 2026/10/19 Can not currently build sqlfluff
;; (setup (:package flymake-sqlfluff)
;;   (:nixpkgs sqlfluff)
;;   (:hook 'sql-mode #'flymake-sqlfluff-load)
;;   (:set flymake-sqlfluff-dialect (symbol-name sql-product))
;;   )
```
