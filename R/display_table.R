# Input: Table, title, optional note, and destination path.
# Output: Writes the Markdown table and returns its path invisibly.
write_display_table <- function(table, title, note = NULL, path, digits = 3) {
  lines <- c(paste0("**", title, "**"), "", if (!is.null(note)) c(note, ""),
             knitr::kable(table, format = "pipe", row.names = FALSE, digits = digits), "")
  writeLines(lines, path)
  invisible(path)
}


