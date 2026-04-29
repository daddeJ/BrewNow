# BrewNow

BrewNow is a full-stack coffee ordering platform with two surfaces:
- Customer app: browse menu, customize drinks, place and track orders
- Owner dashboard: monitor live orders, revenue, and performance metrics

This repository follows a 4-month engineering path:
- Month 1: MVP delivery
- Month 2: Clean architecture and testing
- Month 3: Scalability and real-time updates
- Month 4: Production readiness and CI/CD

## Project Status

Current status: planning and specification stage.

Main specification source:
- Spec/BrewNow_ProjectSpec.docx

Developer learning and execution guide:
- BrewNow_DeveloperTask.md

## Target Architecture

High-level runtime components:
- Frontend (Customer app + Owner dashboard)
- ASP.NET Core 8 Web API
- SQL database (SQL Server or PostgreSQL)
- SignalR hub (real-time dashboard updates)
- Redis cache (from Month 3)

Planned API versioning convention:
- /api/v1/

## Planned Core Endpoints

Customer-facing:
- GET /api/v1/menu
- POST /api/v1/orders
- GET /api/v1/orders/{id}
- PATCH /api/v1/orders/{id}/status

Dashboard-facing:
- GET /api/v1/dashboard/summary
- GET /api/v1/dashboard/orders
- GET /api/v1/dashboard/top-items
- GET /api/v1/dashboard/revenue

## Tech Stack (Planned)

Backend:
- .NET 8, ASP.NET Core Web API
- Entity Framework Core
- SignalR
- Serilog

Testing:
- xUnit
- Moq
- FluentAssertions

Infrastructure and operations:
- Docker and Docker Compose
- GitHub Actions (CI/CD)
- Redis

Frontend:
- React (or HTML plus JavaScript based on final implementation decision)

## Repository Structure

Current:
- .github/ (repo instructions and automation config)
- Spec/ (project specification)
- BrewNow_DeveloperTask.md (developer learning and execution plan)

Planned solution structure:
- BrewNow.Api
- BrewNow.Domain
- BrewNow.Application
- BrewNow.Infrastructure
- BrewNow.Tests

## Developer Task Scripts

Git workflow helper scripts are available in:
- task/git/

Start with:
- task/git/README.md

Included scripts:
- task/git/01-initialize-and-check.ps1
- task/git/02-stage-commit-push.ps1
- task/git/03-create-feature-branch.ps1
- task/git/04-sync-with-main.ps1

## Getting Started

Because the codebase is currently in planning stage, there is no runnable application yet. Use these steps to prepare your environment for implementation.

1. Install prerequisites
- .NET SDK 8
- Git
- Docker Desktop (recommended)
- SQL Server (local or containerized)

2. Clone repository
```bash
git clone <your-repo-url>
cd BrewNow
```

3. Review project documents
- Spec/BrewNow_ProjectSpec.docx
- BrewNow_DeveloperTask.md

4. Start implementation from Month 1 tasks in BrewNow_DeveloperTask.md

## Local Setup Plan (When Code Is Added)

Expected initial commands:
```bash
dotnet new sln -n BrewNow
dotnet new webapi -n BrewNow.Api
dotnet sln add BrewNow.Api
```

Expected migration commands:
```bash
dotnet ef migrations add InitialCreate
dotnet ef database update
```

Expected run command:
```bash
dotnet run --project BrewNow.Api
```

## Branching and Collaboration

Recommended branching convention:
- main: always deployable
- feature/month1-menu-endpoint
- feature/month2-clean-architecture
- fix/<short-bug-description>

Pull request rules (recommended):
- Open PR to main
- Require CI checks to pass
- Require code review before merge

## Engineering Standards

- Use layered architecture and dependency inversion from Month 2 onward
- Keep business logic out of controllers
- Return correct HTTP status codes and consistent error responses
- Add tests for business logic (happy path and failure path)
- Prefer structured logging over ad-hoc text logs
- Avoid breaking API contract shapes once published

## Learning Outcomes

By the end of this project, the developer should be able to:
- Explain full HTTP request lifecycle in ASP.NET Core
- Design and implement clean, testable architecture
- Build scalable async APIs and real-time updates with SignalR
- Implement caching and query optimizations
- Containerize services and manage CI/CD deployments
- Operate services with health checks and structured logs

## Roadmap

- Month 1: Working MVP with core endpoints and environment configs
- Month 2: Refactor to clean architecture and add unit tests
- Month 3: Add pagination, SignalR updates, Redis caching, async audit
- Month 4: Dockerize, add CI/CD, health checks, correlation IDs

## License

No license has been defined yet.
If this repository will be public, add a LICENSE file before release.
