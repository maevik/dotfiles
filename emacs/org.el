;;; org-setup.el -*- lexical-binding: t; -*-

(setq org-startup-indented t
      org-startup-folded 'content
      org-hide-emphasis-markers t
      org-src-preserve-indentation t
      org-edit-src-content-indentation 0)

(add-hook 'org-mode-hook #'visual-line-mode)

(with-eval-after-load 'org
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((emacs-lisp . t) (python . t) (C . t) (shell . t))))
