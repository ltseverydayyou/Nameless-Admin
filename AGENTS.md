# Nameless Admin development

Use the existing NA window shell and shared menu, resize, drag, visibility, appearance, and scrollbar systems for new windows. Include minimize, maximize/restore, and close controls; custom backgrounds and transparency; theme and BuilderIcon customization; and small viewport and touch support. Keep layout definitions in both UI variants and behavior in the runtime. Scrollbar widgets are created automatically by the shared runtime through NAmanage.InstallCustomScrollbars. Use NAmanage.CreateCustomScrollbar only for custom scrolling metrics; do not build or position scrollbar widgets in individual windows or UI files.

The canonical BuilderIcons catalog is https://gitlab.com/ltseverydayyou/ltseverydayyou.gitlab.io/-/raw/main/.well-known/buildericons/icons.json. Validate icon names against this GitLab catalog. Do not use the former user-hosted GitHub catalog.
