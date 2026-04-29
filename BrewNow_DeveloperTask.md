# BrewNow — Developer Learning & Build Task

> **Purpose**: This document is your complete guide to building BrewNow — a real-world coffee ordering system. Every task is paired with the *why* behind the decision. By the end of Month 4 you will have shipped a production-ready system **and** internalized the skills a senior software engineer is expected to own.

---

## How to Use This Document

- Work **month by month**. Do not skip ahead.
- Each month has a **Concepts to Master** section — read it *before* writing any code.
- Each month has **Sprint Tasks** — checkboxes you tick off as you complete them.
- Each month ends with a **Self-Assessment Gate** — answer every question out loud or in writing before proceeding.
- **"Coach Notes"** are insights that won't be obvious from the code alone. They are the things a senior engineer would tell you during code review.

> The goal is not just a working app. It is a developer who can reason about every decision in the system.

---

## 0 — Before You Begin: Foundations

Before writing a single line of code, you must understand the vocabulary of the system. These are not definitions to memorise — they are concepts you will apply immediately and every day.

### 0.1 The Web Request Lifecycle

Every order a customer places travels through this lifecycle. Understanding it end-to-end is the single most important foundation for this project.

| Concept | What it means | Where it appears in BrewNow |
|---|---|---|
| **HTTP** | The language of the web. Every browser-to-server interaction is an HTTP request/response pair. | Every API call the customer app makes |
| **REST** | A convention for structuring HTTP APIs. Resources are nouns (`/orders`). HTTP methods express the action (`POST` = create). | All 8+ endpoints you will build |
| **JSON** | The data format exchanged between the browser and the API. Human-readable, lightweight. | Every request body and response payload |
| **Status Codes** | The server's verdict: `200 OK`, `201 Created`, `400 Bad Request`, `404 Not Found`, `500 Server Error` | Every endpoint you write must return the correct code |

**Learning Exercise**: Before writing any code, draw the lifecycle of a `POST /api/v1/orders` request on paper. Start with the customer clicking "Place Order" and end with the browser showing a confirmation. Include: browser → HTTP request → Kestrel → Middleware pipeline → Controller → Service → Repository → Database → back. You will revisit this diagram at the end of Month 1.

---

### 0.2 ASP.NET Core Concepts

| Concept | What it means | Why it matters |
|---|---|---|
| **Kestrel** | The built-in web server. Listens for TCP connections, builds an `HttpContext` for every request. | You never configure it directly, but knowing it exists explains why your app listens on a port. |
| **Middleware** | Functions that run on *every* request in order. Each can process the request or pass it to `next()`. | **Order matters.** Exception handling before auth. Auth before authorization. |
| **Controller** | A C# class that receives HTTP requests and returns responses. `[ApiController]` enables automatic model binding and validation. | A controller should contain *zero* business logic. Receive, delegate, respond. |
| **Model Binding** | ASP.NET Core automatically deserialises the JSON body into a C# class when you write `[FromBody] PlaceOrderRequest req`. | No manual JSON parsing. The framework does it. |
| **Dependency Injection (DI)** | Objects receive their dependencies rather than creating them. The framework injects `IOrderService` into your controller automatically. | Makes code testable. You can swap implementations without touching callers. |
| **appsettings.json** | Configuration file. Connection strings, feature flags, environment-specific settings live here. | Never hard-code a connection string in C# source. Never commit a password. |

---

### 0.3 Architecture Concepts

| Concept | What it means |
|---|---|
| **Clean Architecture** | A layered design where inner layers (Domain, Application) have *no* dependencies on outer layers (Infrastructure, Presentation). Business logic can be tested without a database or web framework. |
| **Domain Layer** | Pure C# classes representing business concepts: `Order`, `MenuItem`, `OrderItem`. No ASP.NET. No Entity Framework. These are the most stable classes in the system. |
| **Application Layer** | Orchestrates use cases. `IOrderService.PlaceOrderAsync()` lives here. Depends only on Domain. Defines interfaces (`IOrderRepository`) that Infrastructure implements. |
| **Infrastructure Layer** | Implements interfaces from Application. `OrderRepository` uses EF Core to write to the database. The only layer that knows the actual database technology. |
| **Presentation Layer** | Controllers and DTOs. Maps HTTP requests to Application calls and results back to HTTP responses. No business logic. |

---

### 0.4 Data & Frontend Concepts

| Concept | What it means |
|---|---|
| **ORM / EF Core** | Maps C# classes to database tables. Write C# models, EF Core generates and executes SQL. |
| **Migration** | A versioned script that applies a database schema change. Every schema change goes through a migration — never modify the database manually. |
| **DbContext** | EF Core entry point. Exposes `DbSet<T>` per table. Tracks entity changes and translates them to SQL. |
| **SPA** | Single Page Application. Loads once, updates the UI dynamically. The React app calls the API for all data. |
| **SignalR** | Real-time library built into ASP.NET Core. Server pushes updates to connected clients over WebSockets. Used in Month 3 for the live dashboard. |
| **CORS** | Browser security rule blocking cross-origin requests unless the server explicitly allows them. Must be configured for the React app to call the API. |

---

### 0.5 Testing Concepts

| Concept | What it means |
|---|---|
| **Unit Test** | Tests a single class or method in isolation. Dependencies are replaced with mocks. Fast, deterministic. Uses **xUnit** + **Moq**. |
| **Mock** | A fake implementation of an interface used in tests. `mockRepo.Setup(r => r.GetOrderAsync(1)).ReturnsAsync(fakeOrder)`. The real database is never touched. |
| **Integration Test** | Tests multiple components together — usually including the database or HTTP pipeline. Slower, but catches wiring problems unit tests miss. |
| **Arrange / Act / Assert** | The universal unit test structure. *Arrange*: set up inputs and mocks. *Act*: call the method under test. *Assert*: verify the result. |

> **Coach Note**: The value of a unit test is not the test itself — it is the design pressure it applies. If you cannot write a unit test for a method, the method has too many responsibilities or too many hidden dependencies. Let the *pain* of testing guide your refactoring.

---

## System Design Reference

> Keep this section open throughout all four months. Every decision you make should trace back to something defined here.

### Architecture Overview

```
┌─────────────────────────────────┐
│         Browser / SPA           │
│  Customer App  │  Owner Dashboard│
└────────┬────────────────┬───────┘
         │  HTTP / WS     │
         ▼                ▼
┌─────────────────────────────────┐
│       ASP.NET Core 8 API        │
│  Controllers │ SignalR Hub      │
│  Services    │ Middleware       │
└────────┬────────────────┬───────┘
         │                │
         ▼                ▼
┌──────────────┐  ┌───────────────┐
│  SQL Server  │  │     Redis     │
│  (EF Core)   │  │   (Cache)     │
└──────────────┘  └───────────────┘
```

### API Endpoint Map

| Method | URL | Description | Month |
|---|---|---|---|
| `GET` | `/api/v1/menu` | List available menu items | 1 |
| `POST` | `/api/v1/orders` | Place a new order | 1 |
| `GET` | `/api/v1/orders/{id}` | Get order status | 1 |
| `PATCH` | `/api/v1/orders/{id}/status` | Update order status | 1 |
| `GET` | `/api/v1/dashboard/summary` | Today's revenue + order count | 1 |
| `GET` | `/api/v1/dashboard/orders` | Paginated live order list | 2 |
| `GET` | `/api/v1/dashboard/top-items` | Best-selling items | 2 |
| `GET` | `/api/v1/dashboard/revenue` | Revenue by date range | 3 |

### Core Data Models

**MenuItem**
```
Id (int, PK) | Name (string) | BasePrice (decimal) | IsAvailable (bool) | Category (string)
```

**Order**
```
Id (int, PK) | CustomerName (string) | Status (enum: Pending→Brewing→Ready→PickedUp→Cancelled)
PlacedAt (DateTime UTC) | TotalAmount (decimal) | EstimatedMinutes (int)
```

**OrderItem**
```
Id (int, PK) | OrderId (FK) | MenuItemId (FK) | Size (enum: Small/Medium/Large)
Quantity (int) | AddOns (string, JSON) | LineTotal (decimal)
```

---

---

## Month 1 — MVP Delivery

> **Mantra**: *Ship working software fast. Complexity is the enemy of delivery.*

### What You Are Building

A working BrewNow system. Customers can browse the menu and place an order. The owner can see today's summary. The system is deployed to Dev, UAT, and Production environments.

**Deliberately excluded from Month 1**: authentication, real-time updates, pagination, caching, Clean Architecture layers. These are not shortcuts — they are intentional deferral so you build the simplest thing that works, then improve it with understanding.

---

### Concepts to Master — Month 1

#### HTTP Verbs and Status Codes

Every endpoint you write must return the *correct* status code. This is not pedantic — clients (browsers, mobile apps, other services) make decisions based on status codes.

| Status | When to use | BrewNow example |
|---|---|---|
| `200 OK` | GET that returns data | `GET /api/v1/menu` |
| `201 Created` | POST that creates a resource | `POST /api/v1/orders` |
| `204 No Content` | PATCH/PUT with no body returned | `PATCH /api/v1/orders/{id}/status` |
| `400 Bad Request` | Validation failure (missing fields, bad values) | Order with no items |
| `404 Not Found` | Resource does not exist | `GET /api/v1/orders/999` |
| `500 Server Error` | Unhandled exception — caught by global handler | Database down |

> **Coach Note**: `201 Created` is not just a nicety. It also conventionally includes a `Location` header pointing to the new resource. ASP.NET Core's `CreatedAtAction()` generates this automatically. Learn it once, use it always.

#### The `[ApiController]` Contract

Adding `[ApiController]` to a controller gives you three things for free:
1. **Automatic 400 responses** when model validation fails — you don't write `if (!ModelState.IsValid)`.
2. **Automatic JSON body binding** — `[FromBody]` is inferred on complex types.
3. **ProblemDetails format** on errors — a standardised JSON error envelope that all clients can parse.

This is the correct pattern — never write a controller without it.

#### Reading Configuration Correctly

```csharp
// ❌ Wrong — reads raw IConfiguration in a service
public class OrderService
{
    private readonly IConfiguration _config;
    // now your service is coupled to how config is stored
}

// ✅ Correct — bind to a typed class
public class CoffeeSettings
{
    public int MaxItemsPerOrder { get; set; }
    public int DefaultEstimatedMinutes { get; set; }
}

// Program.cs
builder.Services.Configure<CoffeeSettings>(
    builder.Configuration.GetSection("CoffeeSettings"));

// Service constructor
public class OrderService
{
    private readonly CoffeeSettings _settings;
    public OrderService(IOptions<CoffeeSettings> opts)
        => _settings = opts.Value;
}
```

Why? Typed configuration is refactor-safe, testable, and prevents magic string bugs.

#### Dependency Injection Deep Dive

DI has three lifetimes. Choosing the wrong one causes bugs that are painful to trace:

| Lifetime | Created when | Destroyed when | Use for |
|---|---|---|---|
| `AddSingleton` | First request | App shuts down | Expensive shared state (e.g. cache client) |
| `AddScoped` | Each HTTP request | Request ends | Anything that holds a DB connection (`DbContext`) |
| `AddTransient` | Every time it's resolved | Immediately after use | Lightweight, stateless services |

> **Coach Note**: If you register a `Scoped` service inside a `Singleton`, you get a **captive dependency** — the singleton holds onto a stale scoped object. ASP.NET Core will throw an exception at startup if you do this. Understand *why* before you just fix the warning.

---

### Sprint Tasks — Month 1

#### Setup
- [ ] Create solution: `dotnet new sln -n BrewNow`
- [ ] Create API project: `dotnet new webapi -n BrewNow.Api`
- [ ] Add project to solution: `dotnet sln add BrewNow.Api`
- [ ] Add EF Core packages: `Microsoft.EntityFrameworkCore.SqlServer`, `Microsoft.EntityFrameworkCore.Tools`
- [ ] Add Serilog: `Serilog.AspNetCore`
- [ ] Configure git: create `.gitignore` (use `dotnet new gitignore`), create initial commit

#### Data Layer
- [ ] Create `MenuItem`, `Order`, `OrderItem` entity classes with all properties from the data model reference
- [ ] Create `BrewNowDbContext` inheriting `DbContext` with `DbSet<T>` for each entity
- [ ] Configure relationships in `OnModelCreating` (Order → OrderItems, OrderItem → MenuItem)
- [ ] Seed 6 menu items in `OnModelCreating` (at least 2 Hot, 2 Cold, 2 Specialty, with realistic prices)
- [ ] Add connection string to `appsettings.Development.json`
- [ ] Run first migration: `dotnet ef migrations add InitialCreate`
- [ ] Apply migration: `dotnet ef database update`
- [ ] Verify tables exist in the database using a DB tool

#### API Endpoints
- [ ] Implement `MenuController` with `GET /api/v1/menu` — returns list of available (`IsAvailable = true`) items
- [ ] Create `PlaceOrderRequest` DTO with `[Required]` validation attributes
- [ ] Create `OrderItemRequest` DTO
- [ ] Implement `OrdersController` with `POST /api/v1/orders` — creates order, returns `201 Created` with `Location` header
- [ ] Implement `GET /api/v1/orders/{id}` — returns order or `404 Not Found`
- [ ] Implement `PATCH /api/v1/orders/{id}/status` — updates status, returns `204 No Content`
- [ ] Implement `DashboardController` with `GET /api/v1/dashboard/summary` — returns today's order count and total revenue

#### Quality & Configuration
- [ ] Add global exception handler middleware that returns a consistent JSON error response on unhandled exceptions (never expose stack traces in production)
- [ ] Create `appsettings.Development.json`, `appsettings.UAT.json`, `appsettings.Production.json`
- [ ] Create `CoffeeSettings` class and register with `IOptions<T>`
- [ ] Configure CORS in `Program.cs` to allow the frontend origin
- [ ] Add request/response logging via Serilog

#### Deployment
- [ ] Write a deployment bash script that builds and publishes the API to a target environment
- [ ] Deploy to UAT and verify all 5 endpoints work via curl or Postman
- [ ] Fix any bugs found during UAT testing

---

### Key Code Patterns — Month 1

**Minimal correct controller**
```csharp
[ApiController]
[Route("api/v1/[controller]")]
public class OrdersController : ControllerBase
{
    private readonly IOrderService _orderService;

    public OrdersController(IOrderService orderService)
        => _orderService = orderService;

    [HttpPost]
    public async Task<IActionResult> PlaceOrder([FromBody] PlaceOrderRequest req)
    {
        var result = await _orderService.PlaceOrderAsync(req);
        return CreatedAtAction(nameof(GetOrder), new { id = result.Id }, result);
    }

    [HttpGet("{id}")]
    public async Task<IActionResult> GetOrder(int id)
    {
        var order = await _orderService.GetOrderAsync(id);
        if (order is null) return NotFound();
        return Ok(order);
    }
}
```

**DTO with validation**
```csharp
public class PlaceOrderRequest
{
    [Required]
    public string CustomerName { get; set; } = string.Empty;

    [Required, MinLength(1)]
    public List<OrderItemRequest> Items { get; set; } = new();
}

public class OrderItemRequest
{
    [Required]
    public int MenuItemId { get; set; }

    [Required]
    public Size Size { get; set; }

    [Range(1, 10)]
    public int Quantity { get; set; } = 1;
}
```

**Global exception handler middleware**
```csharp
// Register in Program.cs BEFORE all other middleware
app.UseExceptionHandler(appError =>
{
    appError.Run(async context =>
    {
        context.Response.StatusCode = 500;
        context.Response.ContentType = "application/json";
        await context.Response.WriteAsJsonAsync(new
        {
            status = 500,
            message = "An unexpected error occurred."
            // Never expose exception details in production
        });
    });
});
```

---

### Self-Assessment Gate — Month 1

Answer these out loud or in writing. If you cannot, study the relevant section before moving to Month 2.

1. Trace the full lifecycle of `POST /api/v1/orders` from browser to database and back. Name every component that touches the request.
2. Why does `POST /api/v1/orders` return `201` instead of `200`?
3. What does `[ApiController]` give you that a plain `Controller` does not?
4. What is the difference between `AddScoped` and `AddSingleton`? Give a concrete example of misuse.
5. What is a migration? Why is it important that it runs the same in every environment?
6. Why should you never expose a stack trace in a production error response?
7. What is CORS and why do you need to configure it?

---

---

## Month 2 — Clean & Testable

> **Mantra**: *If you cannot test it, you cannot change it safely.*

### What Is Changing

Month 1 produced a working system. Month 2 makes it a *maintainable* system. You will refactor the codebase into Clean Architecture layers and add unit tests. The external API behaviour does not change — only the internal structure.

This is your first experience with the most important professional skill: **refactoring existing code without breaking existing behaviour**.

---

### Concepts to Master — Month 2

#### Why Clean Architecture?

The goal is **dependency direction control**. Outer layers depend on inner layers. Inner layers know nothing about the outside world.

```
┌─────────────────────────────────────────────┐
│  Presentation (Controllers, DTOs)           │
│  depends on ↓                               │
│  ┌─────────────────────────────────────┐    │
│  │  Application (Services, Interfaces) │    │
│  │  depends on ↓                       │    │
│  │  ┌───────────────────────────┐      │    │
│  │  │  Domain (Entities, Enums) │      │    │
│  │  └───────────────────────────┘      │    │
│  └─────────────────────────────────────┘    │
│                                             │
│  Infrastructure (Repos, DbContext)          │
│  implements interfaces from Application ↑  │
└─────────────────────────────────────────────┘
```

The `Domain` layer has **zero external dependencies**. You can run Domain tests without SQL Server, Redis, or ASP.NET Core installed. This is what makes the system cheap to change.

#### SOLID Principles — Applied, Not Memorised

Do not memorise acronyms. Learn to recognise the smell, then apply the principle.

| Principle | The smell that violates it | How it appears in BrewNow |
|---|---|---|
| **S**ingle Responsibility | "I changed X and Y broke" | `OrdersController` handles only HTTP. `OrderService` handles only business logic. `OrderRepository` handles only data. |
| **O**pen/Closed | "Adding a feature requires modifying many existing files" | Adding a new payment method adds a new `IPaymentService` implementation. Existing code is untouched. |
| **L**iskov Substitution | "I can't use a mock here because the concrete class does something extra" | Any `IOrderRepository` implementation (SQL, in-memory, mock) is interchangeable. |
| **I**nterface Segregation | "My service depends on a large interface but uses two methods" | `IDashboardService` and `IOrderService` are separate. Controllers only depend on what they need. |
| **D**ependency Inversion | "I can't test this because it creates a `new SqlConnection()` inside" | `OrderService` depends on `IOrderRepository`. The SQL implementation is injected. |

> **Coach Note**: SOLID is a diagnostic tool. When refactoring is painful, ask *which principle is being violated?* The answer tells you what to fix.

#### Unit Testing Strategy

A unit test has three characteristics:
1. Tests **one class** in isolation
2. Runs in **milliseconds** (no I/O)
3. Is **deterministic** — same result every run

```csharp
public class OrderServiceTests
{
    [Fact]
    public async Task PlaceOrder_ValidRequest_ReturnsCreatedOrder()
    {
        // ARRANGE — set up the world
        var mockRepo = new Mock<IOrderRepository>();
        var mockMenu = new Mock<IMenuService>();
        mockMenu.Setup(m => m.GetItemAsync(1))
                .ReturnsAsync(new MenuItem { Id = 1, Name = "Latte", BasePrice = 130, IsAvailable = true });
        mockRepo.Setup(r => r.CreateAsync(It.IsAny<Order>()))
                .ReturnsAsync((Order o) => { o.Id = 42; return o; });

        var svc = new OrderService(mockRepo.Object, mockMenu.Object);
        var request = new PlaceOrderRequest
        {
            CustomerName = "Ana",
            Items = new List<OrderItemRequest>
            {
                new() { MenuItemId = 1, Size = Size.Medium, Quantity = 1 }
            }
        };

        // ACT — call the code under test
        var result = await svc.PlaceOrderAsync(request);

        // ASSERT — verify the outcome
        Assert.NotNull(result);
        Assert.Equal(42, result.Id);
        Assert.Equal(OrderStatus.Pending, result.Status);
        mockRepo.Verify(r => r.CreateAsync(It.IsAny<Order>()), Times.Once);
    }
}
```

**What to test this month:**
- `PlaceOrderAsync` happy path → returns created order with correct total
- `PlaceOrderAsync` with empty items list → throws `ValidationException`
- `PlaceOrderAsync` with an unavailable menu item → throws `BusinessException`
- `GetDashboardSummaryAsync` → calculates today's revenue correctly

---

### Sprint Tasks — Month 2

#### Project Restructuring
- [ ] Create `BrewNow.Domain` class library project
- [ ] Create `BrewNow.Application` class library project
- [ ] Create `BrewNow.Infrastructure` class library project
- [ ] Create `BrewNow.Tests` xUnit test project
- [ ] Add all projects to the solution
- [ ] Set project references: `Api` → `Application` → `Domain`; `Infrastructure` → `Application`; `Api` → `Infrastructure` (for DI registration only); `Tests` → `Application` + `Domain`

#### Domain Layer
- [ ] Move `MenuItem`, `Order`, `OrderItem` entity classes to `BrewNow.Domain`
- [ ] Move status/size enums to `BrewNow.Domain`
- [ ] Add `ValidationException` and `BusinessException` domain exception classes
- [ ] Verify `BrewNow.Domain` has **zero** NuGet dependencies

#### Application Layer
- [ ] Define `IOrderRepository` interface with `CreateAsync`, `GetByIdAsync`, `GetAllAsync` methods
- [ ] Define `IMenuService` interface
- [ ] Define `IDashboardService` interface
- [ ] Move `OrderService` business logic to Application; implement against interfaces
- [ ] Move `MenuService` to Application
- [ ] Move `DashboardService` to Application
- [ ] Register interfaces and implementations in `Program.cs` via DI

#### Infrastructure Layer
- [ ] Move `BrewNowDbContext` to `BrewNow.Infrastructure`
- [ ] Implement `OrderRepository : IOrderRepository` using EF Core
- [ ] Implement `MenuRepository : IMenuRepository` using EF Core
- [ ] Register infrastructure services in `Program.cs`

#### Controllers (Presentation Layer)
- [ ] Controllers now depend only on `IOrderService`, `IMenuService`, `IDashboardService` — **no direct DbContext usage**
- [ ] Remove any business logic remaining in controllers
- [ ] Map domain exceptions to appropriate HTTP status codes in the global error handler

#### Unit Tests
- [ ] Install `xunit`, `Moq`, `FluentAssertions` NuGet packages in `BrewNow.Tests`
- [ ] Write `PlaceOrder_ValidRequest_ReturnsCreatedOrder` test
- [ ] Write `PlaceOrder_EmptyItemsList_ThrowsValidationException` test
- [ ] Write `PlaceOrder_UnavailableMenuItem_ThrowsBusinessException` test
- [ ] Write `GetDashboardSummary_TodayOrders_CalculatesRevenueCorrectly` test
- [ ] Write at least 4 additional tests covering edge cases you identify
- [ ] Verify all tests pass: `dotnet test`
- [ ] Verify no test hits the database (check for any `DbContext` usage in test project)

#### Structured Logging
- [ ] Replace `Console.WriteLine` with `ILogger<T>` throughout
- [ ] Log at appropriate levels: `Debug` for internals, `Information` for significant events, `Warning` for recoverable problems, `Error` for failures

---

### Key Code Patterns — Month 2

**Interface definition in Application layer**
```csharp
// BrewNow.Application/Interfaces/IOrderRepository.cs
public interface IOrderRepository
{
    Task<Order> CreateAsync(Order order);
    Task<Order?> GetByIdAsync(int id);
    Task<IEnumerable<Order>> GetTodaysOrdersAsync();
    Task UpdateStatusAsync(int id, OrderStatus newStatus);
}
```

**Repository implementation in Infrastructure layer**
```csharp
// BrewNow.Infrastructure/Repositories/OrderRepository.cs
public class OrderRepository : IOrderRepository
{
    private readonly BrewNowDbContext _context;

    public OrderRepository(BrewNowDbContext context)
        => _context = context;

    public async Task<Order> CreateAsync(Order order)
    {
        _context.Orders.Add(order);
        await _context.SaveChangesAsync();
        return order;
    }

    public async Task<Order?> GetByIdAsync(int id)
        => await _context.Orders
            .Include(o => o.Items)
            .FirstOrDefaultAsync(o => o.Id == id);
}
```

**Mapping domain exceptions to HTTP responses**
```csharp
// In global error handler middleware
var exception = context.Features.Get<IExceptionHandlerFeature>()?.Error;
var (statusCode, message) = exception switch
{
    ValidationException => (400, exception.Message),
    BusinessException   => (422, exception.Message),
    NotFoundException   => (404, exception.Message),
    _                   => (500, "An unexpected error occurred.")
};
```

---

### Self-Assessment Gate — Month 2

1. Draw the Clean Architecture dependency diagram. Which direction do the arrows point? Why?
2. Why does `IOrderRepository` exist in the Application layer instead of the Infrastructure layer?
3. What is Dependency Inversion? How does it differ from Dependency Injection?
4. A new junior developer asks: "Why can't I just `new` up a `SqlConnection` in my service?" Give a two-sentence answer.
5. Write the Arrange/Act/Assert structure for a new test: `GetOrder_NonExistentId_ReturnsNull`. What do you mock? What do you assert?
6. Your team wants to switch from SQL Server to PostgreSQL. In a Clean Architecture system, which layers need to change?
7. What is `FluentAssertions` and why does `result.Should().Be(42)` produce better failure messages than `Assert.Equal(42, result)`?

---

---

## Month 3 — Scalable Design

> **Mantra**: *Build for concurrent users. Design once. Never break the API contract.*

### What You Are Building

Real-world load: multiple simultaneous customers, a live dashboard that updates without refreshing, an owner who can filter and page through orders. You will also audit every async method you have written so far — many will have subtle correctness issues.

---

### Concepts to Master — Month 3

#### Async/Await: The Threading Model

Async/await is not just syntax — it is a threading model. Misuse causes deadlocks, wasted threads, and subtle data corruption.

| Pattern | Rule | Reason |
|---|---|---|
| `await` vs `.Result` / `.Wait()` | **Never use `.Result` or `.Wait()`** in ASP.NET Core | They block a thread and cause deadlocks on the ASP.NET Core synchronisation context |
| Fire-and-forget | Use `Task.Run()` **only** when you deliberately don't need the result. Always catch exceptions inside the task. | Uncaught exceptions in `Task.Run()` are silently swallowed |
| `ConfigureAwait(false)` | Use in library code (Domain, Application). Not needed in controllers. | Avoids synchronisation context capture overhead in library code |
| Independent async calls | Use `Task.WhenAll()` when calls are not dependent on each other | Sequential `await` runs tasks one after another; `WhenAll` runs them in parallel |
| Cancellation | Accept and pass `CancellationToken` through the entire call stack | Respects client disconnects; frees resources when the browser navigates away |

**Understand the difference:**
```csharp
// ❌ Sequential — total time = A + B
var menu = await GetMenuAsync();
var summary = await GetSummaryAsync();

// ✅ Parallel — total time = max(A, B)
var menuTask = GetMenuAsync();
var summaryTask = GetSummaryAsync();
var (menu, summary) = await Task.WhenAll(menuTask, summaryTask);
// Note: Task.WhenAll returns Task<TResult[]>, destructuring above is pseudocode
// Real usage:
var results = await Task.WhenAll(menuTask, summaryTask);
var menu = results[0]; var summary = results[1];
```

> **Learning Exercise**: Find every place in your Month 1/2 code that calls `async` methods. Check: are any using `.Result`? Are any sequential that could be parallel? Fix them all.

#### Pagination Contract

Pagination is an API contract. Changing its shape after release is a breaking change for all clients. Define it once and never change it.

```csharp
public class PagedResult<T>
{
    public IEnumerable<T> Items { get; set; } = Enumerable.Empty<T>();
    public int TotalCount { get; set; }
    public int Page { get; set; }
    public int PageSize { get; set; }
    public int TotalPages => (int)Math.Ceiling((double)TotalCount / PageSize);
}
```

**EF Core pagination pattern:**
```csharp
public async Task<PagedResult<Order>> GetOrdersAsync(int page, int pageSize, OrderStatus? status)
{
    var query = _context.Orders
        .Include(o => o.Items)
        .Where(o => status == null || o.Status == status)
        .OrderByDescending(o => o.PlacedAt);

    var total = await query.CountAsync();
    var items = await query
        .Skip((page - 1) * pageSize)
        .Take(pageSize)
        .ToListAsync();

    return new PagedResult<Order>
    {
        Items = items,
        TotalCount = total,
        Page = page,
        PageSize = pageSize
    };
}
```

#### The N+1 Query Problem

This is one of the most common performance bugs in applications using an ORM.

```csharp
// ❌ N+1 — 1 query for orders, then N queries for items (one per order)
var orders = await _context.Orders.ToListAsync();
foreach (var order in orders)
{
    // EF Core lazy-loads Items here — one query per order
    Console.WriteLine(order.Items.Count);
}

// ✅ Eager loading — 1 query with JOIN
var orders = await _context.Orders
    .Include(o => o.Items)
    .ToListAsync();
```

> **Coach Note**: In a test environment with 10 orders, N+1 is invisible. In production with 10,000 orders, it is a catastrophic query flood. Always `Include()` navigation properties you know you will use. Use `AsNoTracking()` for read-only queries.

#### SignalR: Real-Time Updates

Month 1 used polling (refresh every 10 seconds). Month 3 replaces it with SignalR — a persistent WebSocket connection. This is an important architectural lesson: build the simple thing first, replace it when you understand *why* it falls short.

**Hub definition:**
```csharp
// BrewNow.Api/Hubs/OrderHub.cs
public class OrderHub : Hub
{
    public async Task JoinDashboard()
        => await Groups.AddToGroupAsync(Context.ConnectionId, "dashboard");
}
```

**Broadcasting from a service:**
```csharp
public class OrderService : IOrderService
{
    private readonly IHubContext<OrderHub> _hub;

    public async Task<OrderResponse> PlaceOrderAsync(PlaceOrderRequest req)
    {
        var order = await _repo.CreateAsync(MapToEntity(req));
        // Notify all connected dashboard clients
        await _hub.Clients.Group("dashboard")
            .SendAsync("OrderPlaced", MapToDto(order));
        return MapToDto(order);
    }
}
```

**Register SignalR in Program.cs:**
```csharp
builder.Services.AddSignalR();
// ...
app.MapHub<OrderHub>("/hubs/orders");
```

#### Redis Caching

The menu rarely changes, but `GET /api/v1/menu` is called by every customer on page load. Caching it in Redis eliminates redundant database queries.

**Cache invalidation rule**: When the owner toggles a menu item's availability, the cache must be invalidated. A stale cache showing an unavailable item is a product bug.

```csharp
public async Task<IEnumerable<MenuItem>> GetMenuAsync()
{
    const string cacheKey = "menu:available";
    var cached = await _cache.GetStringAsync(cacheKey);
    if (cached is not null)
        return JsonSerializer.Deserialize<IEnumerable<MenuItem>>(cached)!;

    var items = await _repo.GetAvailableItemsAsync();
    await _cache.SetStringAsync(cacheKey, JsonSerializer.Serialize(items),
        new DistributedCacheEntryOptions { AbsoluteExpirationRelativeToNow = TimeSpan.FromMinutes(5) });

    return items;
}
```

---

### Sprint Tasks — Month 3

#### Async Audit
- [ ] Search entire codebase for `.Result` and `.Wait()` — fix all occurrences
- [ ] Identify at least two places where sequential awaits can be converted to `Task.WhenAll()`
- [ ] Add `CancellationToken` parameter to all repository and service methods
- [ ] Pass `CancellationToken` from controller actions through to EF Core queries

#### Pagination
- [ ] Create `PagedResult<T>` response class in Application layer
- [ ] Implement `GET /api/v1/dashboard/orders?page=1&pageSize=20&status=Brewing`
- [ ] Add EF Core query with `Skip` / `Take` and `CountAsync` for total
- [ ] Return `PagedResult<OrderSummary>` from the endpoint
- [ ] Write unit tests for the pagination logic (verify `TotalPages` calculation)

#### Dashboard Endpoints
- [ ] Implement `GET /api/v1/dashboard/top-items` — returns top 5 items by order count
- [ ] Implement `GET /api/v1/dashboard/revenue?from=2026-04-01&to=2026-04-30`
- [ ] Ensure all EF Core queries use `.AsNoTracking()` for read-only operations

#### N+1 Query Audit
- [ ] Review all EF Core queries — add `.Include()` wherever navigation properties are used
- [ ] Add `.AsNoTracking()` to all read-only queries
- [ ] Run SQL Server Profiler or EF Core logging to verify query count per request

#### SignalR
- [ ] Add `Microsoft.AspNetCore.SignalR` package
- [ ] Create `OrderHub` class with `JoinDashboard()` method
- [ ] Register SignalR in `Program.cs` and map the hub endpoint
- [ ] Inject `IHubContext<OrderHub>` into `OrderService`
- [ ] Broadcast `OrderPlaced` event when an order is created
- [ ] Broadcast `OrderStatusChanged` event when status is patched
- [ ] Update the owner dashboard frontend to connect to the hub and update the UI on events

#### Redis Caching
- [ ] Add `StackExchange.Redis` package
- [ ] Add Redis connection to `appsettings.json`
- [ ] Register `IDistributedCache` with Redis in `Program.cs`
- [ ] Cache `GET /api/v1/menu` response in Redis with 5-minute TTL
- [ ] Invalidate the menu cache when `IsAvailable` is toggled on any menu item
- [ ] Add a docker-compose service for Redis for local development

#### Load Testing
- [ ] Run 50 concurrent `POST /api/v1/orders` requests (use `k6`, `Bombardier`, or a bash script with `curl &`)
- [ ] Verify all 50 complete without `500` errors
- [ ] Check database for 50 correctly saved orders

---

### Key Code Patterns — Month 3

**Controller with cancellation token**
```csharp
[HttpGet]
public async Task<IActionResult> GetOrders(
    [FromQuery] int page = 1,
    [FromQuery] int pageSize = 20,
    [FromQuery] OrderStatus? status = null,
    CancellationToken cancellationToken = default)
{
    var result = await _dashboardService.GetOrdersAsync(page, pageSize, status, cancellationToken);
    return Ok(result);
}
```

---

### Self-Assessment Gate — Month 3

1. What is the difference between `await task1; await task2;` and `await Task.WhenAll(task1, task2)`? When would you choose each?
2. Explain the N+1 query problem with a concrete example from BrewNow. How does `Include()` fix it?
3. What is `AsNoTracking()` and when should you use it?
4. Why did Month 1 use polling and Month 3 use SignalR? What specific problem does SignalR solve that polling cannot?
5. What happens to the Redis cache if the database is updated directly (bypassing the API)?
6. A `CancellationToken` is passed to your service. The client disconnects. What happens in EF Core if you are mid-query?
7. What is a `PagedResult<T>` and why is it defined in Month 3 rather than Month 1?

---

---

## Month 4 — Production Ready

> **Mantra**: *Own the full lifecycle. One `git push` deploys everything.*

### What You Are Building

The system runs in Docker, deploys automatically when code merges to `main`, logs structured events queryable in production, and has a health check endpoint that monitoring systems can poll. You own the full lifecycle from code commit to running container.

---

### Concepts to Master — Month 4

#### Docker Fundamentals

| Term | Definition | BrewNow context |
|---|---|---|
| **Image** | A read-only blueprint. Contains OS layer, runtime, and application code. Tagged with a version: `brewnow-api:1.2.0` | You build this from your Dockerfile |
| **Container** | A running instance of an image. Isolated process with its own filesystem and network. | `docker run` creates a container from your image |
| **Multi-stage build** | Uses a large build image (SDK ~800 MB) to compile, then copies output into a small runtime image (~100 MB). | You write two `FROM` blocks in your Dockerfile |
| **docker-compose** | Runs multiple containers as a single stack. API + SQL Server + Redis start with one command. | Your local dev environment |
| **Volume** | Persistent storage that survives container restarts. | SQL Server data, Redis data |

**Production Dockerfile (multi-stage):**
```dockerfile
# Stage 1 — Build
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY . .
RUN dotnet restore BrewNow.Api/BrewNow.Api.csproj
RUN dotnet publish BrewNow.Api/BrewNow.Api.csproj -c Release -o /app/publish

# Stage 2 — Runtime
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime
WORKDIR /app
COPY --from=build /app/publish .
# Never run as root in production
USER app
ENTRYPOINT ["dotnet", "BrewNow.Api.dll"]
```

> **Coach Note**: Why multi-stage? The SDK image includes compilers, debuggers, and build tools — none of which belong in a production container. A smaller image = smaller attack surface + faster pull time. This is a security and operational decision in one.

#### CI/CD Pipeline Design

A CI/CD pipeline is not a convenience — it is the **enforcement mechanism** that keeps the codebase always deployable.

| Stage | Trigger | What it does |
|---|---|---|
| **CI** | Pull Request opened | Checkout → Restore → Build → Run all tests. PR **cannot merge** if any stage fails. |
| **CD (UAT)** | Merge to `main` | Build Docker image → Tag with commit SHA → Push to registry → Deploy to UAT |
| **CD (Production)** | Release tag created | Deploy tagged image to Production. **Requires manual approval gate.** |

**Why tests block deployment:**
If a test fails in CI, the merge is blocked. The broken code never reaches UAT or Production. This is the contract: *main is always deployable.* Every developer on the team depends on this guarantee.

**GitHub Actions — CI pipeline (`.github/workflows/ci.yml`):**
```yaml
name: CI

on:
  pull_request:
    branches: [main]

jobs:
  build-and-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-dotnet@v4
        with:
          dotnet-version: '8.0.x'
      - run: dotnet restore
      - run: dotnet build --no-restore
      - run: dotnet test --no-build --verbosity normal
```

#### Structured Logging

Log messages are for machines as much as humans. Structured logs (JSON) can be queried, filtered, alerted on, and aggregated. Unstructured logs (`"Order 42 placed"`) cannot.

**What every log line must include in BrewNow:**
- `CorrelationId` — traces a request across all log lines
- `OrderId` — allows filtering all events for a specific order
- `ElapsedMs` — performance baseline for SLA monitoring

**Example log entry:**
```json
{
  "timestamp": "2026-04-29T10:23:11Z",
  "level": "Information",
  "messageTemplate": "Order {OrderId} placed by {CustomerName}",
  "OrderId": 1042,
  "CustomerName": "Ana",
  "CorrelationId": "abc-123",
  "ElapsedMs": 34
}
```

**Correlation ID middleware:**
```csharp
public class CorrelationIdMiddleware
{
    private readonly RequestDelegate _next;

    public CorrelationIdMiddleware(RequestDelegate next) => _next = next;

    public async Task InvokeAsync(HttpContext context)
    {
        var correlationId = context.Request.Headers["X-Correlation-ID"].FirstOrDefault()
            ?? Guid.NewGuid().ToString();

        context.Response.Headers["X-Correlation-ID"] = correlationId;

        using (Serilog.Context.LogContext.PushProperty("CorrelationId", correlationId))
        {
            await _next(context);
        }
    }
}
```

#### Health Checks

A health check endpoint tells your monitoring system whether the application and its dependencies are healthy. It is the difference between discovering an outage from a user complaint and discovering it from an automated alert.

```csharp
// Program.cs
builder.Services.AddHealthChecks()
    .AddDbContextCheck<BrewNowDbContext>("database")
    .AddRedis(builder.Configuration.GetConnectionString("Redis")!, "redis");

app.MapHealthChecks("/health", new HealthCheckOptions
{
    ResponseWriter = UIResponseWriter.WriteHealthCheckUIResponse
});
```

---

### Sprint Tasks — Month 4

#### Docker
- [ ] Write `Dockerfile` in the solution root using multi-stage build (SDK → aspnet runtime)
- [ ] Ensure the container runs as a non-root user
- [ ] Write `docker-compose.yml` with three services: `api`, `db` (SQL Server), `cache` (Redis)
- [ ] Add environment variable overrides for connection strings in docker-compose
- [ ] Test: `docker-compose up` starts the full system with no manual steps
- [ ] Test: `POST /api/v1/orders` works against the Dockerised stack

#### Health Checks
- [ ] Add `Microsoft.Extensions.Diagnostics.HealthChecks.EntityFrameworkCore` package
- [ ] Implement `GET /health` endpoint returning `200` with DB and Redis status
- [ ] Test: bring Redis down, confirm `/health` reports `Degraded` not `Healthy`

#### Structured Logging
- [ ] Add `CorrelationIdMiddleware` — generates/propagates `X-Correlation-ID` header
- [ ] Register middleware in `Program.cs` (before all other middleware)
- [ ] Configure Serilog output format as JSON with `CorrelationId` enrichment
- [ ] Verify every log line for `POST /api/v1/orders` includes `CorrelationId` and `OrderId`
- [ ] Verify no PII (passwords, full customer details) appears in logs

#### CI Pipeline (GitHub Actions)
- [ ] Create `.github/workflows/ci.yml`
- [ ] Trigger on pull requests to `main`
- [ ] Steps: checkout → setup .NET → restore → build → test
- [ ] Test: open a PR with a failing test — confirm the PR is blocked
- [ ] Test: fix the test, confirm the PR unblocks

#### CD Pipeline (GitHub Actions)
- [ ] Create `.github/workflows/cd.yml`
- [ ] Trigger on push to `main`
- [ ] Steps: build Docker image → tag with `${{ github.sha }}` → push to container registry → deploy to UAT
- [ ] Add a manual approval gate for Production deployment
- [ ] Test: merge a small change to `main`, confirm UAT is updated automatically

#### Git Branching Discipline (enforce from now on)
- [ ] Create all features on `feature/month4-{description}` branches
- [ ] All merges go through PRs (no direct pushes to `main`)
- [ ] Every PR requires CI to pass

#### Optional: Domain Events with MediatR
- [ ] Add `MediatR` package
- [ ] Define `OrderPlacedEvent` and `OrderStatusChangedEvent` as domain events
- [ ] Replace direct `IHubContext` calls in services with event publishing
- [ ] Add `OrderPlacedEventHandler` that broadcasts the SignalR notification

---

### Key Code Patterns — Month 4

**docker-compose.yml**
```yaml
version: '3.8'
services:
  api:
    build: .
    ports:
      - "8080:8080"
    environment:
      - ConnectionStrings__DefaultConnection=Server=db;Database=BrewNow;User=sa;Password=${DB_PASSWORD};TrustServerCertificate=True
      - ConnectionStrings__Redis=cache:6379
    depends_on:
      - db
      - cache

  db:
    image: mcr.microsoft.com/mssql/server:2022-latest
    environment:
      - SA_PASSWORD=${DB_PASSWORD}
      - ACCEPT_EULA=Y
    volumes:
      - sqldata:/var/opt/mssql

  cache:
    image: redis:7-alpine

volumes:
  sqldata:
```

> **Security Note**: Never hardcode `${DB_PASSWORD}` value in `docker-compose.yml`. Use a `.env` file that is **never committed to git**. Add `.env` to `.gitignore`.

---

### Self-Assessment Gate — Month 4

1. What is the difference between a Docker image and a Docker container?
2. Why is a multi-stage Dockerfile better than a single-stage Dockerfile for a production application?
3. A developer pushes code that breaks two unit tests. What happens in your CI/CD pipeline?
4. What is `X-Correlation-ID` and why does every log line need it?
5. Why should a container never run as root?
6. What is the purpose of a health check endpoint? Who calls it, and when?
7. What is a manual approval gate in a CD pipeline, and when is it appropriate?
8. You want to see all log lines for `OrderId = 1042` in production. What makes this query possible?

---

---

## Architecture Evolution Summary

| Month | Architecture State | What it Enables |
|---|---|---|
| **1 — MVP** | Single project. Controllers call DbContext directly. | Fast delivery. Real user feedback. |
| **2 — Clean** | 4-layer solution. Interfaces. Unit tests. | Safe refactoring. Testable business logic. |
| **3 — Scalable** | Async everywhere. SignalR. Redis. Pagination. | Concurrent users. Real-time dashboard. |
| **4 — Production** | Docker. CI/CD. Structured logging. Health checks. | Repeatable deployments. Operational visibility. |

> **Core principle**: Each month is a multiplier on the previous. Month 2's clean architecture makes Month 3's scalability work safer to introduce. Month 3's performance makes Month 4's production deployment worth running. Nothing is wasted.

---

## Developer Growth Targets

### Technical Skills by Month End

| Month | Must be able to explain | Must be able to do |
|---|---|---|
| 1 | Full HTTP request lifecycle for `POST /api/v1/orders` | Build and deploy a REST API to 3 environments |
| 2 | Why `IOrderRepository` exists and what DI solves | Write a unit test using xUnit and Moq without help |
| 3 | Difference between sequential and parallel async calls | Add a paginated, filtered endpoint with EF Core |
| 4 | What a CI pipeline does and why tests block deployment | Write a Dockerfile and trigger a deployment via `git push` |

### The Developer Evolution

| From | To |
|---|---|
| Feature implementer | System thinker |
| "It works on my machine" | "It works in production" |
| Code changes are scary | Code changes are covered by tests |
| Manual deployments | One `git push` deploys everything |
| Logs are for debugging | Logs are for operating |

### Interview Narrative (what to say after 4 months)

> "I built BrewNow — a full-stack coffee ordering system with a customer ordering app and an owner dashboard. I delivered an MVP in Month 1, refactored it into Clean Architecture with unit tests in Month 2, added real-time order tracking via SignalR and Redis caching in Month 3, and Dockerised the system with a full CI/CD pipeline in Month 4. I own the full lifecycle from feature branch to production container."

---

## Appendix — Quick Reference

### HTTP Status Code Cheatsheet

| Code | When to use in BrewNow |
|---|---|
| `200 OK` | GET requests that return data |
| `201 Created` | `POST /api/v1/orders` |
| `204 No Content` | `PATCH /api/v1/orders/{id}/status` |
| `400 Bad Request` | Validation failure |
| `401 Unauthorized` | No or invalid token |
| `403 Forbidden` | Authenticated but not permitted (customer accessing dashboard) |
| `404 Not Found` | Order or menu item does not exist |
| `409 Conflict` | Invalid state transition |
| `500 Internal Server Error` | Unhandled exception, caught by global handler |

### NuGet Packages by Month

| Package | Purpose | Month |
|---|---|---|
| `Microsoft.EntityFrameworkCore.SqlServer` | EF Core SQL Server provider | 1 |
| `Microsoft.EntityFrameworkCore.Tools` | Migrations CLI | 1 |
| `Serilog.AspNetCore` | Structured logging | 1 |
| `xunit` | Unit test runner | 2 |
| `Moq` | Mocking library | 2 |
| `FluentAssertions` | Readable test assertions | 2 |
| `Microsoft.AspNetCore.SignalR` | Real-time WebSocket hub | 3 |
| `StackExchange.Redis` | Redis cache client | 3 |
| `MediatR` | Domain events (optional) | 4 |

### Git Branching Convention

| Branch | Purpose |
|---|---|
| `main` | Always deployable. Protected. CI runs on all PRs. |
| `feature/month1-menu-endpoint` | One branch per feature. Merge via PR. |
| `fix/order-status-transition` | Bug fix branches. |

### Recommended Learning Resources

| Topic | Resource |
|---|---|
| ASP.NET Core fundamentals | [learn.microsoft.com/aspnet/core](https://learn.microsoft.com/aspnet/core) |
| Clean Architecture | *Clean Architecture* by Robert C. Martin |
| EF Core | [learn.microsoft.com/ef/core](https://learn.microsoft.com/ef/core) |
| Unit testing in .NET | [learn.microsoft.com/dotnet/core/testing](https://learn.microsoft.com/dotnet/core/testing) |
| Docker fundamentals | [docs.docker.com/get-started](https://docs.docker.com/get-started) |
| GitHub Actions | [docs.github.com/actions](https://docs.github.com/actions) |
| SOLID principles | *Agile Principles, Patterns, and Practices* by Robert C. Martin |
| Async/await deep dive | Stephen Cleary — [blog.stephencleary.com](https://blog.stephencleary.com) |
