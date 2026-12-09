.PHONY: help build test run clean

help: ## コマンド一覧を表示する
	@grep -E '^[a-z]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  make %-8s %s\n", $$1, $$2}'

build: ## 全体をビルドする（API とテストを含む）
	lake build

test: ## テスト（証明と #eval）をビルドして実行する
	lake build AcrosticTest

run: ## API サーバーを起動する（http://127.0.0.1:3000）
	lake build acrostic-api
	lake exe acrostic-api

clean: ## ビルド成果物を削除する（.lake/packages は残す）
	rm -rf .lake/build
