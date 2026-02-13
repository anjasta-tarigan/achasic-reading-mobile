# Development Guidelines for AI Agent (Flutter Expert Version)

This document defines enforceable, context-aware standards to ensure generated Flutter code is secure, consistent, performant, and maintainable, specifically optimized for headless environments and resource-constrained hardware.

---

## 1. Core Principles (Flutter-Centric)

### **DRY & SOLID**
- **SRP**: UI (Widgets) ≠ Logic (Providers/Bloc) ≠ Data (Repositories).
- **DIP**: Always depend on abstract Repository classes, not concrete API implementations.
- **OCP**: Use Composition over Inheritance for UI components.

### **SoC – Layered Architecture**
Strict folder structure for `lib/`:
- `core/`: Global constants, themes, error handling, and shared utils.
- `data/`: Models (DTOs), Data Sources (Remote/Local), and Repository implementations.
- `domain/`: Abstract Repository interfaces and Entities (Business Logic).
- `presentation/`: Pages, reusable widgets, and State Management logic.

### **Fail-Fast & Secure by Default**
- Validate all JSON/API inputs using `freezed` or `json_serializable`.
- Use `dart_code_metrics` or `flutter_lints` for strict static analysis.
- Never store sensitive keys in `Strings`. Use `flutter_secure_storage`.

---


## 2. Code Style & Formatting
- **Naming**: 
  - `lower_snake_case` for files and directories.
  - `PascalCase` for Classes and Widgets.
  - `camelCase` for variables and methods.
- **Formatting**: Hard limit **80 characters** per line. Use trailing commas for better formatting.
- **Documentation**: No comments unless explaining complex business logic or platform-specific workarounds (e.g., `MethodChannel` quirks).

---

## 3. Headless & Tooling Rules
- **No GUI Dependency**: All tasks must be executable via Flutter CLI (`flutter pub run`, `flutter test`).
- **Asset Management**: Organize assets in `assets/images/`, `assets/fonts/`, etc., and register them manually in `pubspec.yaml`.
- **Testing**:
  - Unit Tests: 90%+ coverage for `domain/` and `data/` layers.
  - Widget Tests: Required for core UI features.
  - Integration Tests: Mock physical device interactions for CI/CD readiness.

---

## 4. AI Agent Instructions
- **Project Context**: Detect if the project uses `Riverpod`, `Bloc`, or `Provider`. Do not mix state management libraries.
- **Type Safety**: Never use `dynamic`. Define explicit Types/Interfaces for everything.
- **Widget Consistency**: Follow Material 3 standards unless Cupertino is explicitly requested.
- **Build History**: Upon completion, generate `build_history.md` containing:
  - Project Purpose & Tech Stack.
  - Key architectural decisions (e.g., "Used Riverpod for state hydration").
  - List of modified files with brief rationale.
  - Performance considerations applied.

---

## 5. Security (OWASP Mobile Top 10)
- Sanitize user inputs before rendering/sending to API.
- Use `http` or `dio` with Interceptors for global error handling and logging.
- Ensure `Content-Security-Policy` (CSP) logic if targeting Flutter Web.

---

## 6. Mandatory Analysis Options (Linter Rules)
When initializing the project, the AI MUST generate an `analysis_options.yaml` file with the following strict configuration to ensure code quality without a heavy IDE:

```yaml
include: package:flutter_lints/flutter.yaml

linter:
  rules:
    # Error Prevention
    - always_use_package_imports
    - avoid_print
    - avoid_web_libraries_in_flutter
    - empty_statements
    - no_logic_in_create_state
    - valid_regexps
    
    # Performance (Critical for 8GB RAM)
    - prefer_const_constructors
    - prefer_const_constructors_in_immutables
    - prefer_const_declarations
    - prefer_const_literals_to_create_immutables
    
    # Style & Maintainability
    - camel_case_types
    - library_names
    - file_names
    - curly_braces_in_flow_control_structures
    - prefer_final_locals
    - sort_child_properties_last
    - use_key_in_widget_constructors

---

##  Important Dos and Don'ts
### Don't:
  - Never execute 'flutter run' or any GUI-dependent commands.

### Do:
  - Always make sure the project is scalable and maintainable.
  - Ensure all dependencies are the latest stable versions unless specified otherwise.
  - Regularly validate code against the defined linter rules.
  - Keep performance optimizations in mind, especially for devices with limited resources.
  - Document any significant architectural decisions in the `build_history.md` file.
  - Always make sure to follow code principles rules strictly.
  - Always check and fix any problems with 'dart analyze' before finishing the task.
  - Always search from the internet for best practices if you are unsure about something.
  - Always set up application identity and permissions properly for Android platform.
  - Always design the UI with modern design principles in mind, ensuring responsiveness and accessibility.
  - Always generate task and workflow before starting any coding work.