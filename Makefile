.PHONY: check lint typecheck test ratchet

check: lint typecheck test ratchet

lint:
	uv run ruff check .
	uv run ruff format --check .

typecheck:
	uv run mypy .

test:
	uv run pytest -q

ratchet:
	python3 scripts/agent_ratchet.py
