# Lint source modules and measure the code exercised by both offline test levels.
files <- list.files("R", pattern = "[.]R$", full.names = TRUE)
rules <- list(assignment_linter = lintr::assignment_linter(), trailing_whitespace_linter = lintr::trailing_whitespace_linter())
for (path in c(files, list.files("scripts", pattern = "[.]R$", full.names = TRUE))) {
    issues <- lintr::lint(path, linters = rules)
    if (length(issues)) stop(paste(issues, collapse = "\n"))
}
tests <- list.files("tests", pattern = "[.]R$", recursive = TRUE, full.names = TRUE)
coverage <- covr::file_coverage(files, tests)
print(coverage)
dir.create("results", showWarnings = FALSE)
covr::report(coverage, file = "results/coverage.html", browse = FALSE)
