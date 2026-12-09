;;; init.el -*- lexical-binding: t; -*-

(setq inhibit-startup-screen t
      make-backup-files nil
      ring-bell-function #'ignore
      scroll-margin 5
      scroll-conservatively 101
      scroll-preserve-screen-position t
      custom-file (locate-user-emacs-file "custom.el"))

(setq-default indent-tabs-mode nil
              tab-width 4)

(let ((dir (locate-user-emacs-file "autosave/")))
  (unless (file-directory-p dir)
    (with-file-modes #o700
      (make-directory dir t)))
  (unless (eql (file-modes dir) #o700)
    (set-file-modes dir #o700))
  (add-to-list 'auto-save-file-name-transforms `(".*" ,dir sha256)))

(electric-pair-mode 1)
(savehist-mode 1)
(save-place-mode 1)
(global-auto-revert-mode 1)

(when (fboundp 'move-text-default-bindings)
  (move-text-default-bindings))

(setq ido-completion-auto-help nil
      ido-enable-flex-matching t)
(ido-mode 1)
(ido-everywhere 1)

(with-eval-after-load 'package
  (add-to-list 'package-archives
               '("melpa" . "https://melpa.org/packages/") t))

(setq frame-background-mode 'dark
      display-line-numbers-type 'relative
      display-line-numbers-grow-only t
      display-line-numbers-current-absolute t
      whitespace-style '(face spaces tabs space-mark))
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'find-file-hook #'whitespace-mode)

(menu-bar-mode -1)
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))
(add-to-list 'default-frame-alist
             '(font . "Iosevka Nerd Font Mono-16"))
(column-number-mode 1)

(let ((config-dir (file-name-directory
                   (file-truename (or load-file-name buffer-file-name)))))
  (load (expand-file-name "color.el" config-dir) nil 'nomessage)
  (enable-theme 'gruber-custom)
  (dolist (file '("dev.el" "org.el"))
    (load (expand-file-name file config-dir) nil 'nomessage)))

(load custom-file 'noerror 'nomessage)
