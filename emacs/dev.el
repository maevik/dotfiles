;;; dev.el -*- lexical-binding: t; -*-

(setq compilation-scroll-output t
      compilation-window-height 12)
(add-hook 'compilation-filter-hook #'ansi-color-compilation-filter)
(keymap-global-set "C-c c" #'compile)
(keymap-global-set "C-c r" #'recompile)

(add-to-list 'display-buffer-alist
             '("\\`\\*compilation\\*\\'"
               (display-buffer-reuse-window display-buffer-at-bottom)))

(setq project-vc-extra-root-markers
      '("Cargo.toml" "go.mod" "go.work" "Makefile" "CMakeLists.txt"
        "compile_commands.json" "pyproject.toml" "tsconfig.json" "package.json"))

(when (and (fboundp 'treesit-available-p)
           (treesit-available-p)
           (fboundp 'typescript-ts-mode-maybe))
  (add-to-list 'auto-mode-alist '("\\.[cm]ts\\'" . typescript-ts-mode-maybe)))

(dolist (path '("~/.local/bin" "~/go/bin"
                "~/.cargo/bin" "~/.npm-global/bin"))
  (let ((dir (expand-file-name path)))
    (unless (member dir exec-path)
      (add-to-list 'exec-path dir t)
      (setenv "PATH"
              (concat (or (getenv "PATH") "")
                      path-separator dir)))))

(setq eglot-autoshutdown t
      eglot-sync-connect nil
      eldoc-echo-area-use-multiline-p nil
      eldoc-display-functions '(eldoc-display-in-echo-area))

(defconst m/eglot-servers
  '(((c-mode c-ts-mode c++-mode c++-ts-mode) . "clangd")
    ((rust-mode rust-ts-mode) . "rust-analyzer")
    ((go-mode go-ts-mode go-mod-ts-mode) . "gopls")
    ((python-mode python-ts-mode) . "pylsp")
    ((js-mode js-ts-mode js2-mode typescript-mode
      typescript-ts-mode tsx-ts-mode) . "typescript-language-server"))
  "modes and executables to check before starting eglot automatically.")

(defun m/eglot-ensure ()
  "start eglot for supported local files with an installed server."
  (when (and buffer-file-name
             (not (file-remote-p buffer-file-name)))
    (dolist (entry m/eglot-servers)
      (when (and (memq major-mode (car entry))
                 (executable-find (cdr entry))
                 (or (not (derived-mode-p 'rust-mode 'rust-ts-mode))
                     (locate-dominating-file default-directory
                                              "Cargo.toml")))
        (eglot-ensure)))))

(add-hook 'find-file-hook #'m/eglot-ensure)
