.PHONY: provision down sh

provision:
	docker compose up --build -d

down:
	docker compose down

sh:
	docker compose run --rm --no-deps app sh
