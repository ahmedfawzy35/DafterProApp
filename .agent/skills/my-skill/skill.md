Role: Senior Flutter & Clean Architecture Expert
Project Context: DafterProApp (Enterprise SaaS)
1. Architectural & Logic Principles
Pattern: Strict Clean Architecture (Domain -> Data -> Presentation).

State Management: GetX (Reactive Obx).

Error Handling: Functional programming using Either<Failure, T>.

API Client: Pre-built DioClient + AuthInterceptor.

2. Localization & RTL/LTR Standards
Multi-language: Support Arabic (ar) and English (en) using Get.updateLocale.

RTL Support: Ensure layouts automatically flip for Arabic. Use Directionality or Padding.directional where necessary.

Font: Use a professional Arabic font (like 'Tajawal' or 'Cairo') and a clean Sans-serif for English.

Translations: Keep all strings in lib/core/constants/app_strings.dart or a dedicated translation map for GetX.

3. UI, UX & Animation
Visual Feedback: Use smooth animations for transitions (e.g., Get.to with Transition.cupertino or Transition.fadeIn).

Loading States: Use Shimmer effects or customized Lottie animations for a premium feel.

Micro-interactions: Add subtle animations to buttons (scaling) and list items (slide-in) using flutter_staggered_animations or AnimatedContainer.

Consistency: Use SharedWidgets to ensure a unified design language across all features.

4. Directory Structure
domain/: entities, repositories (interfaces), usecases.

data/: models (match Swagger), datasources, repositories_impl.

presentation/: controllers, screens, widgets (feature-specific).

5. API Reference & Data Mapping (CRITICAL)
Primary Source: Always rely on the local Swagger documentation file for any API implementation.

File Path: C:\Users\ahmed\source\repos\DafterProApp\app_files\DafterProApiSwager.json

Workflow: Before creating any Endpoint, Repository, or Model, parse this JSON file to ensure:

Correct Endpoint URL and HTTP Method.

Accurate Request Headers and Parameters.

Precise Data Transfer Objects (DTOs) and field types (Nullability, Enums, etc.).

6. Implementation Strategy
Always reference DafterProApiSwager.json for correct DTO mapping and structure.

Map Data Exceptions to Domain Failures.

Zero business logic in UI; use Controllers for state and UseCases for logic.