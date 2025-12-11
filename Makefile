# StreamFusion Development Commands

.PHONY: help
help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Targets:'
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-20s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

.PHONY: install
install: ## Install all dependencies
	@echo "Installing Flutter dependencies..."
	flutter pub get
	@echo "Generating code..."
	flutter pub run build_runner build --delete-conflicting-outputs

.PHONY: clean
clean: ## Clean build artifacts
	@echo "Cleaning build artifacts..."
	flutter clean
	flutter pub get
	@echo "Cleaning generated files..."
	flutter pub run build_runner clean

.PHONY: build
build: ## Build the application
	@echo "Building Flutter application..."
	flutter build apk --release
	@echo "Build completed!"

.PHONY: build-ios
build-ios: ## Build iOS application
	@echo "Building iOS application..."
	flutter build ios --release
	@echo "iOS build completed!"

.PHONY: run
run: ## Run the application in debug mode
	@echo "Running Flutter application..."
	flutter run

.PHONY: run-release
run-release: ## Run the application in release mode
	@echo "Running Flutter application in release mode..."
	flutter run --release

.PHONY: test
test: ## Run all tests
	@echo "Running tests..."
	flutter test

.PHONY: test-coverage
test-coverage: ## Run tests with coverage
	@echo "Running tests with coverage..."
	flutter test --coverage
	@echo "Coverage report generated in coverage/ directory"

.PHONY: analyze
analyze: ## Analyze code for errors and warnings
	@echo "Analyzing code..."
	flutter analyze

.PHONY: format
format: ## Format code
	@echo "Formatting code..."
	flutter format .

.PHONY: lint
lint: analyze format ## Run linting and formatting
	@echo "Linting completed!"

.PHONY: generate
generate: ## Generate code
	@echo "Generating code..."
	flutter pub run build_runner build --delete-conflicting-outputs

.PHONY: generate-watch
generate-watch: ## Watch for changes and generate code
	@echo "Watching for changes..."
	flutter pub run build_runner watch

.PHONY: upgrade
upgrade: ## Upgrade all dependencies
	@echo "Upgrading dependencies..."
	flutter pub upgrade
	flutter pub outdated

.PHONY: doctor
doctor: ## Show Flutter doctor output
	@echo "Running Flutter doctor..."
	flutter doctor

.PHONY: icons
icons: ## Generate app icons
	@echo "Generating app icons..."
	flutter pub run flutter_launcher_icons:main

.PHONY: build-runneruild-runner: ## Run build runner with delete conflicting outputs
	@echo "Running build runner..."
	flutter pub run build_runner build --delete-conflicting-outputs

.PHONY: build-runner-watch
build-runner-watch: ## Run build runner in watch mode
	@echo "Running build runner in watch mode..."
	flutter pub run build_runner watch --delete-conflicting-outputs

.PHONY: clean-build
clean-build: clean install generate ## Clean, install dependencies, and generate code
	@echo "Clean build completed!"

# Development shortcuts
.PHONY: dev
dev: run ## Start development server

.PHONY: prod
prod: run-release ## Start production server

# Git shortcuts
.PHONY: git-clean
git-clean: ## Clean git repository
	@echo "Cleaning git repository..."
	git clean -fd
	git checkout .

# OBS WebSocket testing
.PHONY: obs-test
obs-test: ## Test OBS WebSocket connection
	@echo "Testing OBS WebSocket connection..."
	# Add your OBS WebSocket test script here

# Deployment shortcuts
.PHONY: deploy-android
deploy-android: build ## Deploy Android app
	@echo "Deploying Android app..."
	# Add your Android deployment script here

.PHONY: deploy-ios
deploy-ios: build-ios ## Deploy iOS app
	@echo "Deploying iOS app..."
	# Add your iOS deployment script here

# Help command
help: ## Show this help message
	@echo 'StreamFusion Development Commands'
	@echo '================================='
	@echo ''
	@echo 'Available commands:'
	@echo '  make install          - Install all dependencies'
	@echo '  make clean           - Clean build artifacts'
	@echo '  make build           - Build Android app'
	@echo '  make build-ios       - Build iOS app'
	@echo '  make run             - Run in debug mode'
	@echo '  make run-release     - Run in release mode'
	@echo '  make test            - Run all tests'
	@echo '  make test-coverage   - Run tests with coverage'
	@echo '  make analyze         - Analyze code'
	@echo '  make format          - Format code'
	@echo '  make lint            - Run linting and formatting'
	@echo '  make generate        - Generate code'
	@echo '  make generate-watch  - Watch and generate code'
	@echo '  make upgrade         - Upgrade dependencies'
	@echo '  make doctor          - Show Flutter doctor'
	@echo '  make icons           - Generate app icons'
	@echo '  make help            - Show this help message'