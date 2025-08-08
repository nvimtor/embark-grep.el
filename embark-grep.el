;;; embark-grep.el --- Integration between Embark and grep-mode -*- lexical-binding: t -*-

;; Copyright (C) 2025 Vitor Leal

;; Author: Vitor Leal <hello@vitorl.com>
;; Version: 0.1.0
;; Package-Requires: ((emacs) (embark) (s))

;; This file is not part of GNU Emacs.

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.
;;
;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
;; GNU General Public License for more details.
;;
;; You should have received a copy of the GNU General Public License
;; along with this program. If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:
;;
;; This package integrates Embark with grep-mode. It provides a target
;; finder for filenames in a `grep-mode' buffer, allowing you to act
;; on them. It also adds an action to exclude a file's results
;; from the grep buffer.
;;
;; To use, enable `embark-grep-mode' in `grep-mode' buffers, for example:
;; (add-hook 'grep-mode-hook #'embark-grep-mode)

;;; Code:

(require 'embark)
(require 'grep)
(require 's)

(defun embark-grep-exclude-file (filename)
  "Exclude results for FILENAME from the current grep buffer.
This function is an Embark action and receives the target as an
argument."
  (when (and (derived-mode-p 'grep-mode) filename)
    (save-excursion
      (let ((inhibit-read-only t)
            (kill-whole-line t))
        (goto-char (point-min))
        (while (not (eobp))
          (beginning-of-line)
          (let ((file-on-line (grep-file-at-point (point))))
            (if (and file-on-line (s-starts-with? file-on-line filename))
                (progn
                  (setq-local
                   grep-num-matches-found
                   (1- grep-num-matches-found))
                  (kill-line))
              (forward-line 1))))))))

(defun embark-grep--target-finder ()
  "Create a `grep-file` target in a `grep-mode` buffer.
This target is the filename at point."
  (when-let* (((derived-mode-p 'grep-mode))
              (bounds (bounds-of-thing-at-point 'filename))
              (file (buffer-substring-no-properties (car bounds) (cdr bounds))))
    `(grep-file ,file ,@bounds)))

(defvar-keymap embark-grep-map
  :doc "Keymap for Embark `grep-file` targets."
  :parent embark-file-map
  "x" #'embark-grep-exclude-file)

(define-minor-mode embark-grep-mode
  "Minor mode for Embark integration with grep-mode."
  :init-value nil
  :lighter " Embark-Grep"
  :global nil
  :predicate (grep-mode)
  (if embark-grep-mode
      (progn
        (add-to-list 'embark-target-finders #'embark-grep--target-finder)
        (add-to-list 'embark-keymap-alist '(grep-file . embark-grep-map)))
    (setq embark-target-finders (delete #'embark-grep--target-finder embark-target-finders))
    (setq embark-keymap-alist (assq-delete-all 'grep-file embark-keymap-alist))))

(provide 'embark-grep)

;;; embark-grep.el ends here
