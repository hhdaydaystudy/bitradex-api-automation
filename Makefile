# BitRadeX API Automation Framework Makefile

.PHONY: help install test test-api clean lint format

help:
	@echo "Available commands:"
	@echo "  install    - Install dependencies"
	@echo "  test       - Run all tests"
	@echo "  test-api   - Run API tests only"
	@echo "  clean      - Clean test reports and cache"
	@echo "  lint       - Run code linting"
	@echo "  format     - Format code"


install:
	pip install -r requirements.txt

test:
	./scripts/run_test_with_reports.sh

test-api:
	robot -d reports tests/api/

clean:
	rm -rf reports/
	find . -type d -name "__pycache__" -exec rm -rf {} +
	find . -type f -name "*.pyc" -delete

lint:
	robot --dryrun tests/

format:
	python -m black scripts/ src/
