.PHONY: lint format breaking generate build tidy

lint:
	buf lint
	buf format --diff --exit-code

format:
	buf format -w

breaking:
	buf breaking --against '.git#branch=main'

generate:
	buf generate

build:
	go build ./...

tidy:
	go mod tidy
