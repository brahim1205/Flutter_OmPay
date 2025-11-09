
# 🏗️ Architecture OMPay - Modélisation Mermaid

## 📊 Diagramme de Classes - Modèles de Données

```mermaid
classDiagram
    class User {
        +String id
        +String name
        +String phoneNumber
        +String email
        +String passwordHash
        +String role
        +Decimal balance
        +Boolean isVerified
        +Boolean isActive
        +DateTime createdAt
        +DateTime updatedAt
        +DateTime lastLoginAt
        +create()
        +findById()
        +findByPhoneNumber()
        +update()
        +updateBalance()
        +addToBalance()
        +subtractFromBalance()
        +verifyPassword()
    }

    class Transaction {
        +String id
        +String userId
        +String type
        +Decimal amount
        +String description
        +String recipientPhone
        +String recipientName
        +String status
        +String reference
        +DateTime createdAt
        +DateTime updatedAt
        +DateTime completedAt
        +create()
        +findById()
        +findByUserId()
        +updateStatus()
        +getStats()
    }

    User ||--o{ Transaction : "has many"

    class TransactionType {
        <<enumeration>>
        TRANSFER
        PAYMENT
        RECHARGE
        WITHDRAWAL
    }

    class TransactionStatus {
        <<enumeration>>
        PENDING
        COMPLETED
        FAILED
        CANCELLED
    }

    Transaction --> TransactionType
    Transaction --> TransactionStatus
```

## 🏛️ Diagramme de Composants - Architecture Générale

```mermaid
graph TB
    subgraph "Frontend - Flutter"
        A[MaterialApp] --> B[GoRouter]
        B --> C[SplashScreen]
        B --> D[OnboardingScreen]
        B --> E[Auth Screens]
        B --> F[DashboardScreen]
        B --> G[Transaction Screens]
        B --> H[Wallet Screens]
        B --> I[Settings Screens]

        subgraph "Core Layer"
            J[AppTheme]
            K[AppColors]
            L[AppConstants]
            M[ApiService]
            N[StorageService]
        end

        subgraph "Features"
            O[Auth Feature]
            P[Dashboard Feature]
            Q[Transactions Feature]
            R[Wallet Feature]
            S[Settings Feature]
        end

        F --> J
        F --> K
        F --> L
        F --> M
        F --> N
