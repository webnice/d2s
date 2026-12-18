## Project tooling makefile
##
## Проектные переопределения команд Makefile.
## Команды, не используемые проектом, оставлены пустыми.

## Сценарий по умолчанию - отображение доступных команд.
## Цель объявлена первой в файле, иначе сценарий по умолчанию перехватывается
## первой же целью-пустышкой (embed, build и последующими).
default: help
.PHONY: default

## Основной исполняемый файл проекта.
BIN01 := $(DIR)/bin/$(APP)
## Файл с идентификатором процесса запущенного приложения.
PIDF01 := $(DIR)/run/$(APP).pid
PIDN01 = $(shell if [ -f "$(PIDF01)" ]; then cat "$(PIDF01)"; fi)

## Встраивание статических ресурсов в приложение.
embed:
.PHONY: embed

## Компиляция проекта.
build:
	@mkdir -p "$(DIR)/bin"; true
	@MAINPACKAGES=`go list -f '{{if eq .Name "main"}}{{.ImportPath}} {{end}}' ./... 2>/dev/null`; \
	if [ -n "$${MAINPACKAGES}" ]; then \
		for PKG in $${MAINPACKAGES}; do \
			NAME=`basename "$${PKG}"`; \
			go build -o "$(DIR)/bin/$${NAME}" "$${PKG}" || exit 1; \
		done; \
	else \
		go build ./...; \
	fi
.PHONY: build

## Запуск приложения в режиме разработки.
dev:
.PHONY: dev

## Запуск приложения в продакшн режиме.
run:
.PHONY: run

## Принудительное завершение процесса запущенного приложения.
kill:
	@if [ ! "$(PIDN01)x" = "x" ]; then \
		sudo kill -KILL "$(PIDN01)" 2>/dev/null; \
		if [ $$? -ne 0 ]; then \
			echo "Нет такого процесса: $(PIDN01)"; \
		else \
			rm "$(PIDF01)" 2>/dev/null; true; \
		fi; \
	else \
		echo "Файл '$(PIDF01)' отсутствует или пуст."; \
	fi
.PHONY: kill

## Вывод на экран версии приложения.
version: v
.PHONY: version
v:
	@"$(BIN01)" version 2>/dev/null; true
.PHONY: v

## Сборка RPM пакета.
rpm:
.PHONY: rpm

## Создание директорий миграций.
migration-mkdir:
.PHONY: migration-mkdir

## Команды инструментов миграций.
migration-commands:
.PHONY: migration-commands

## Помощь по дополнительным командам проекта.
define PROJECT_HELP
	@echo "    build                - Компиляция приложения."
	@echo "    kill                 - Принудительное завершение процесса приложения."
	@echo "    version              - Вывод на экран версии приложения."
endef
export PROJECT_HELP
