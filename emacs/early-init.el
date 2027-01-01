;;; early-init.el --- Emacs 27+ pre-initialisation config -*- lexical-binding: t -*-

;;; Commentary:

;; Emacs 27+ loads this file before (normally) calling
;; `package-initialize'.  We use this file to suppress that automatic
;; behaviour so that startup is consistent across Emacs versions.

;;; Code:

(setq package-enable-at-startup nil)

;; Emacs 31 会对缺少 lexical-binding cookie 的 .el 文件告警。
;; custom.el 与 .session 是 Emacs/第三方包自动生成的数据文件（非代码），
;; 每次保存都会整份重写，无法手工加 cookie，因此精确屏蔽这两个文件的告警；
;; 其余源码文件若缺 cookie 仍会正常提示。
(setq warning-suppress-log-types
      (list (list 'files 'missing-lexbind-cookie
                  (abbreviate-file-name (expand-file-name "custom.el" user-emacs-directory)))
            (list 'files 'missing-lexbind-cookie
                  (abbreviate-file-name (expand-file-name ".session" user-emacs-directory)))))

;; So we can detect this having been loaded
(provide 'early-init)

;;; early-init.el ends here
