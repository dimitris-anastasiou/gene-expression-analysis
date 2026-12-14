.PHONY: help audit analysis test coverage

help:
	@echo "audit     Validate sample identities and summarize raw arrays"
	@echo "analysis  Run the full comparison, verify outputs and render HTML"
	@echo "test      Run statistics and array checks"
	@echo "coverage  Lint R code and generate an HTML coverage report"

audit:
	Rscript --vanilla scripts/run.R audit

analysis:
	Rscript --vanilla scripts/run.R full
	Rscript --vanilla scripts/render.R

test:
	Rscript --vanilla scripts/test.R

coverage:
	Rscript --vanilla scripts/quality.R
