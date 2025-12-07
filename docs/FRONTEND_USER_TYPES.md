# Frontend Integration: User Types (B2C & B2B)

## Overview

The API now supports two distinct user types:
- **B2C (Couples)**: Basic users getting married - limited to 1 site by default
- **B2B (Wedding Planners)**: Professional users managing multiple weddings

## User Types

### B2C - Couples (Basic Users)
- Default user type for new registrations
- Limited to creating 1 wedding site (free plan)
- Focused on single-wedding experience
- Simple dashboard showing their wedding site

### B2B - Wedding Planners
- Professional account type
- Can manage multiple wedding sites
- Company profile with business info
- Advanced dashboard with multi-site overview
- Start with 14-day trial on Pro plan

---

## Registration

### B2C Registration (Default)
```http
POST /api/v1/auth/register
Content-Type: application/json

{
  "user": {
    "email": "couple@example.com",
    "password": "securepassword",
    "password_confirmation": "securepassword",
    "name": "John & Jane"
  }
}
```

### B2B Registration (Wedding Planner)
```http
POST /api/v1/auth/register
Content-Type: application/json

{
  "user": {
    "email": "planner@weddingco.com",
    "password": "securepassword",
    "password_confirmation": "securepassword",
    "name": "Sarah Smith",
    "role": "wedding_planner",
    "company_name": "Elegant Weddings Co",
    "phone": "+1 555-123-4567",
    "website": "https://elegantweddings.com",
    "bio": "Professional wedding planner with 10+ years experience"
  }
}
```

**Response** (for both types):
```json
{
  "user": {
    "id": 1,
    "email": "user@example.com",
    "name": "User Name",
    "avatar_url": null,
    "role": "couple",
    "created_at": "2024-12-07T10:00:00Z",
    "user_type": "b2c",
    "company_info": null,
    "plan_info": {
      "plan": "free",
      "features": [
        "1 wedding site",
        "10 AI generations",
        "100MB storage",
        "Basic templates"
      ]
    },
    "subscription_info": {
      "status": "none",
      "ends_at": null,
      "trial_ends_at": null,
      "trial_days_remaining": 0,
      "is_active": false
    },
    "limits": {
      "sites": {
        "limit": 1,
        "used": 0,
        "remaining": 1,
        "can_create": true
      },
      "ai_generations": {
        "limit": 10,
        "used": 0,
        "remaining": 10,
        "can_use": true
      },
      "storage_mb": {
        "limit": 100,
        "used": 0,
        "remaining": 100
      }
    }
  },
  "message": "Signed up successfully."
}
```

---

## Current User Profile

### GET /api/v1/me

Returns the current user with all limits and subscription info.

**Response for B2B User:**
```json
{
  "id": 2,
  "email": "planner@weddingco.com",
  "name": "Sarah Smith",
  "avatar_url": null,
  "role": "wedding_planner",
  "created_at": "2024-12-07T10:00:00Z",
  "user_type": "b2b",
  "company_info": {
    "company_name": "Elegant Weddings Co",
    "phone": "+1 555-123-4567",
    "website": "https://elegantweddings.com",
    "bio": "Professional wedding planner..."
  },
  "plan_info": {
    "plan": "pro",
    "features": [
      "5 wedding sites",
      "200 AI generations",
      "2GB storage",
      "All templates",
      "Custom domain",
      "Priority support"
    ]
  },
  "subscription_info": {
    "status": "trialing",
    "ends_at": null,
    "trial_ends_at": "2024-12-21T10:00:00Z",
    "trial_days_remaining": 14,
    "is_active": true
  },
  "limits": {
    "sites": {
      "limit": 5,
      "used": 2,
      "remaining": 3,
      "can_create": true
    },
    "ai_generations": {
      "limit": 200,
      "used": 15,
      "remaining": 185,
      "can_use": true
    },
    "storage_mb": {
      "limit": 2000,
      "used": 45.5,
      "remaining": 1954.5
    }
  }
}
```

---

## Update Profile

### PUT /api/v1/me

**B2C users can update:**
- `name`
- `avatar_url`

**B2B users can also update:**
- `company_name`
- `phone`
- `website`
- `bio`

**Request (B2B):**
```http
PUT /api/v1/me
Content-Type: application/json
Authorization: Bearer <token>

{
  "user": {
    "name": "Sarah Johnson",
    "company_name": "Elegant Weddings LLC",
    "phone": "+1 555-987-6543",
    "website": "https://elegantweddings.co",
    "bio": "Award-winning wedding planner specializing in luxury destination weddings"
  }
}
```

---

## Dashboard

### GET /api/v1/me/dashboard

Returns a dashboard summary tailored to the user type.

**B2C Dashboard Response:**
```json
{
  "user_type": "b2c",
  "site": {
    "id": 1,
    "slug": "john-and-jane-2024",
    "couple_names": "John & Jane",
    "wedding_date": "2024-06-15",
    "is_published": true,
    "guests_count": 150,
    "confirmed_count": 87,
    "website_generated": true
  },
  "limits": {
    "ai_generations": {
      "used": 5,
      "limit": 10,
      "remaining": 5
    }
  },
  "subscription": {
    "status": "none",
    "plan": "free",
    "is_active": false
  }
}
```

**B2B Dashboard Response:**
```json
{
  "user_type": "b2b",
  "summary": {
    "total_sites": 8,
    "upcoming_weddings": 5,
    "total_guests": 1250,
    "confirmed_guests": 890
  },
  "upcoming_weddings": [
    {
      "id": 12,
      "slug": "sarah-mike-spring-2024",
      "couple_names": "Sarah & Mike",
      "wedding_date": "2024-03-20",
      "guests_count": 200,
      "confirmed_count": 145
    },
    {
      "id": 15,
      "slug": "emma-david-summer",
      "couple_names": "Emma & David",
      "wedding_date": "2024-06-01",
      "guests_count": 150,
      "confirmed_count": 102
    }
  ],
  "limits": {
    "sites": {
      "used": 8,
      "limit": 50,
      "remaining": 42
    },
    "ai_generations": {
      "used": 45,
      "limit": 1000,
      "remaining": 955
    }
  },
  "subscription": {
    "status": "active",
    "plan": "business",
    "trial_days_remaining": 0,
    "is_active": true
  }
}
```

---

## Plans & Pricing

### Available Plans

| Plan | Sites | AI Generations | Storage | Price |
|------|-------|----------------|---------|-------|
| Free | 1 | 10 | 100MB | $0 |
| Basic | 1 | 50 | 500MB | $9/mo |
| Pro | 5 | 200 | 2GB | $29/mo |
| Business | 50 | 1000 | 10GB | $99/mo |
| Enterprise | Unlimited | Unlimited | Unlimited | Custom |

### Plan Features

```javascript
const planFeatures = {
  free: [
    "1 wedding site",
    "10 AI generations",
    "100MB storage",
    "Basic templates"
  ],
  basic: [
    "1 wedding site",
    "50 AI generations",
    "500MB storage",
    "All templates",
    "Custom domain"
  ],
  pro: [
    "5 wedding sites",
    "200 AI generations",
    "2GB storage",
    "All templates",
    "Custom domain",
    "Priority support"
  ],
  business: [
    "50 wedding sites",
    "1000 AI generations",
    "10GB storage",
    "All templates",
    "Custom domains",
    "Priority support",
    "White-label options"
  ],
  enterprise: [
    "Unlimited sites",
    "Unlimited AI generations",
    "Unlimited storage",
    "All features",
    "Dedicated support",
    "Custom integrations"
  ]
};
```

---

## Limit Enforcement

### Site Creation Limit

When trying to create a site beyond the limit:

```http
POST /api/v1/sites
```

**Error Response (403 Forbidden):**
```json
{
  "error": "Site limit reached",
  "limit": 1,
  "used": 1,
  "upgrade_required": true
}
```

### AI Generation Limit

When trying to use AI beyond the limit:

```http
POST /api/v1/sites/:site_id/ai/generate
```

**Error Response (403 Forbidden):**
```json
{
  "error": "AI generation limit reached",
  "limit": 10,
  "used": 10,
  "upgrade_required": true
}
```

---

## Frontend Implementation Guide

### 1. Registration Flow

```jsx
// Registration form component
function RegisterForm() {
  const [userType, setUserType] = useState('b2c');
  const [formData, setFormData] = useState({});

  const handleSubmit = async () => {
    const payload = {
      user: {
        email: formData.email,
        password: formData.password,
        password_confirmation: formData.passwordConfirmation,
        name: formData.name,
        ...(userType === 'b2b' && {
          role: 'wedding_planner',
          company_name: formData.companyName,
          phone: formData.phone,
          website: formData.website,
          bio: formData.bio
        })
      }
    };

    const response = await fetch('/api/v1/auth/register', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload)
    });

    const data = await response.json();
    // Handle response...
  };

  return (
    <form onSubmit={handleSubmit}>
      {/* User type selector */}
      <div className="user-type-selector">
        <button
          type="button"
          className={userType === 'b2c' ? 'active' : ''}
          onClick={() => setUserType('b2c')}
        >
          Getting Married
        </button>
        <button
          type="button"
          className={userType === 'b2b' ? 'active' : ''}
          onClick={() => setUserType('b2b')}
        >
          Wedding Planner
        </button>
      </div>

      {/* Common fields */}
      <input name="email" placeholder="Email" required />
      <input name="password" type="password" placeholder="Password" required />
      <input name="name" placeholder="Your Name" required />

      {/* B2B-specific fields */}
      {userType === 'b2b' && (
        <>
          <input name="companyName" placeholder="Company Name" required />
          <input name="phone" placeholder="Phone Number" />
          <input name="website" placeholder="Website URL" />
          <textarea name="bio" placeholder="About your business" />
        </>
      )}

      <button type="submit">Create Account</button>
    </form>
  );
}
```

### 2. Dashboard Routing

```jsx
// Dashboard router based on user type
function Dashboard() {
  const { user } = useAuth();

  if (user.user_type === 'b2b') {
    return <PlannerDashboard user={user} />;
  }

  return <CoupleDashboard user={user} />;
}

// B2C Dashboard
function CoupleDashboard({ user }) {
  const [dashboard, setDashboard] = useState(null);

  useEffect(() => {
    fetch('/api/v1/me/dashboard', {
      headers: { Authorization: `Bearer ${token}` }
    })
      .then(res => res.json())
      .then(setDashboard);
  }, []);

  return (
    <div className="couple-dashboard">
      <h1>Your Wedding</h1>

      {dashboard?.site ? (
        <WeddingSiteCard site={dashboard.site} />
      ) : (
        <CreateSitePrompt />
      )}

      <UsageLimits limits={user.limits} />
    </div>
  );
}

// B2B Dashboard
function PlannerDashboard({ user }) {
  const [dashboard, setDashboard] = useState(null);

  useEffect(() => {
    fetch('/api/v1/me/dashboard', {
      headers: { Authorization: `Bearer ${token}` }
    })
      .then(res => res.json())
      .then(setDashboard);
  }, []);

  return (
    <div className="planner-dashboard">
      <h1>Wedding Planner Dashboard</h1>

      {/* Summary stats */}
      <div className="stats-grid">
        <StatCard label="Total Weddings" value={dashboard?.summary.total_sites} />
        <StatCard label="Upcoming" value={dashboard?.summary.upcoming_weddings} />
        <StatCard label="Total Guests" value={dashboard?.summary.total_guests} />
        <StatCard label="Confirmed" value={dashboard?.summary.confirmed_guests} />
      </div>

      {/* Upcoming weddings list */}
      <UpcomingWeddingsList weddings={dashboard?.upcoming_weddings} />

      {/* Usage limits */}
      <UsageLimits limits={dashboard?.limits} showSites={true} />

      {/* Subscription status */}
      {dashboard?.subscription.status === 'trialing' && (
        <TrialBanner daysRemaining={dashboard.subscription.trial_days_remaining} />
      )}
    </div>
  );
}
```

### 3. Limit Checking Before Actions

```jsx
// Hook to check limits before actions
function useLimitCheck() {
  const { user, refreshUser } = useAuth();

  const canCreateSite = () => {
    return user.limits.sites.can_create;
  };

  const canUseAi = () => {
    return user.limits.ai_generations.can_use;
  };

  const handleLimitError = (error) => {
    if (error.upgrade_required) {
      // Show upgrade modal
      showUpgradeModal({
        message: error.error,
        currentUsage: error.used,
        limit: error.limit
      });
    }
  };

  return { canCreateSite, canUseAi, handleLimitError, refreshUser };
}

// Usage in component
function CreateSiteButton() {
  const { canCreateSite, handleLimitError } = useLimitCheck();

  const handleClick = async () => {
    if (!canCreateSite()) {
      handleLimitError({
        error: "Site limit reached",
        upgrade_required: true,
        used: user.limits.sites.used,
        limit: user.limits.sites.limit
      });
      return;
    }

    // Proceed with site creation...
  };

  return (
    <button
      onClick={handleClick}
      disabled={!canCreateSite()}
    >
      Create New Wedding Site
      {!canCreateSite() && <UpgradeIcon />}
    </button>
  );
}
```

### 4. Usage Display Component

```jsx
function UsageLimits({ limits, showSites = false }) {
  return (
    <div className="usage-limits">
      {showSites && (
        <UsageBar
          label="Wedding Sites"
          used={limits.sites.used}
          limit={limits.sites.limit}
          unlimited={limits.sites.remaining === 'unlimited'}
        />
      )}

      <UsageBar
        label="AI Generations"
        used={limits.ai_generations.used}
        limit={limits.ai_generations.limit}
        unlimited={limits.ai_generations.remaining === 'unlimited'}
      />

      <UsageBar
        label="Storage"
        used={limits.storage_mb.used}
        limit={limits.storage_mb.limit}
        unit="MB"
        unlimited={limits.storage_mb.remaining === 'unlimited'}
      />
    </div>
  );
}

function UsageBar({ label, used, limit, unit = '', unlimited }) {
  const percentage = unlimited ? 0 : (used / limit) * 100;
  const isWarning = percentage >= 80;
  const isDanger = percentage >= 95;

  return (
    <div className="usage-bar">
      <div className="usage-header">
        <span>{label}</span>
        <span>
          {unlimited ? (
            'Unlimited'
          ) : (
            `${used}${unit} / ${limit}${unit}`
          )}
        </span>
      </div>

      {!unlimited && (
        <div className="progress-bar">
          <div
            className={`progress ${isWarning ? 'warning' : ''} ${isDanger ? 'danger' : ''}`}
            style={{ width: `${Math.min(percentage, 100)}%` }}
          />
        </div>
      )}
    </div>
  );
}
```

### 5. Upgrade Modal

```jsx
function UpgradeModal({ isOpen, onClose, message, currentPlan }) {
  const plans = ['basic', 'pro', 'business', 'enterprise'];
  const currentIndex = plans.indexOf(currentPlan);
  const availableUpgrades = plans.slice(currentIndex + 1);

  const handleUpgrade = async (plan) => {
    const response = await fetch('/api/v1/payments/create-checkout', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      },
      body: JSON.stringify({ plan })
    });

    const { checkout_url } = await response.json();
    window.location.href = checkout_url;
  };

  return (
    <Modal isOpen={isOpen} onClose={onClose}>
      <h2>Upgrade Your Plan</h2>
      <p>{message}</p>

      <div className="upgrade-options">
        {availableUpgrades.map(plan => (
          <PlanCard
            key={plan}
            plan={plan}
            onSelect={() => handleUpgrade(plan)}
          />
        ))}
      </div>
    </Modal>
  );
}
```

---

## Subscription Status Handling

### Trial Banner
```jsx
function TrialBanner({ daysRemaining }) {
  if (daysRemaining <= 0) return null;

  const urgency = daysRemaining <= 3 ? 'urgent' :
                  daysRemaining <= 7 ? 'warning' : 'info';

  return (
    <div className={`trial-banner ${urgency}`}>
      <span>
        {daysRemaining} day{daysRemaining !== 1 ? 's' : ''} left in your trial
      </span>
      <button onClick={() => showUpgradeModal()}>
        Upgrade Now
      </button>
    </div>
  );
}
```

### Subscription Status Badge
```jsx
function SubscriptionBadge({ status }) {
  const statusConfig = {
    none: { label: 'Free', color: 'gray' },
    trialing: { label: 'Trial', color: 'blue' },
    active: { label: 'Active', color: 'green' },
    past_due: { label: 'Past Due', color: 'orange' },
    canceled: { label: 'Canceled', color: 'red' },
    unpaid: { label: 'Unpaid', color: 'red' }
  };

  const config = statusConfig[status] || statusConfig.none;

  return (
    <span className={`badge badge-${config.color}`}>
      {config.label}
    </span>
  );
}
```

---

## Error Handling Summary

| Error | Status Code | Action |
|-------|-------------|--------|
| Site limit reached | 403 | Show upgrade modal |
| AI limit reached | 403 | Show upgrade modal |
| Storage limit reached | 403 | Show upgrade modal |
| Trial expired | 402 | Redirect to payment |
| Subscription past due | 402 | Show payment update |
