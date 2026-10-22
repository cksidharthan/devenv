-- templ language server: Go-based HTML templates (*.templ), proxies Go requests to gopls.

return {
  cmd = { 'templ', 'lsp' },
  filetypes = { 'templ' },
  root_markers = { 'go.work', 'go.mod', '.git' },
}
