# Select tests by folder or filename without accepting empty selections.
args <- commandArgs(trailingOnly = TRUE)
files <- list.files("tests", pattern = "[.]R$", recursive = TRUE, full.names = TRUE)
if (identical(args, "--list")) {
    writeLines(files)
    quit(status = 0)
}
if (identical(args, "--light")) {
    files <- files[!startsWith(files, "tests/full/")]
    args <- character()
}
if (length(args)) files <- files[startsWith(files, paste0("tests/", args[1]))]
if (!length(files)) stop("No matching tests")
for (path in list.files("R", full.names = TRUE)) source(path)
for (path in files) source(path, local = new.env())
