# Frontend Guests Integration Specification

## Overview

This document provides frontend integration specifications for the guest management system, where guests are organized by wedding sites (marriages).

---

## API Endpoints

### Base URL
```
http://localhost:3000/api/v1
```

### Authentication
All endpoints require JWT authentication:
```
Authorization: Bearer <token>
```

---

## REST API Endpoints

### 1. Get Guests for a Specific Site/Marriage

```http
GET /api/v1/sites/:site_id/guests
Authorization: Bearer <token>
```

**Query Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| `status` | string | Filter by RSVP status: `pending`, `confirmed`, `declined`, `maybe` |
| `q` | string | Search by name or email |
| `page` | number | Page number (default: 1) |
| `items` | number | Items per page (default: 25) |

**Response: 200 OK**
```json
{
  "site": {
    "id": 1,
    "slug": "marie-jean-2025",
    "couple_names": "Marie & Jean",
    "wedding_date": "2025-06-15"
  },
  "guests": [
    {
      "id": 1,
      "first_name": "Pierre",
      "last_name": "Dupont",
      "full_name": "Pierre Dupont",
      "email": "pierre@example.com",
      "phone": "+33612345678",
      "rsvp_status": "confirmed",
      "rsvp_at": "2025-01-15T10:30:00Z",
      "dietary_requirements": "vegetarian",
      "notes": "Allergic to nuts",
      "plus_one_allowed": true,
      "plus_one_name": "Sophie Dupont",
      "table_number": 5,
      "total_guests": 2,
      "group_name": "Family",
      "site_id": 1,
      "site_info": {
        "id": 1,
        "slug": "marie-jean-2025",
        "couple_names": "Marie & Jean",
        "wedding_date": "2025-06-15"
      }
    }
  ],
  "stats": {
    "total": 50,
    "confirmed": 30,
    "pending": 15,
    "declined": 5,
    "maybe": 0,
    "total_attending": 45
  },
  "pagination": {
    "current_page": 1,
    "total_pages": 2,
    "total_count": 50,
    "per_page": 25
  }
}
```

---

### 2. Get All Guests Across All Sites (Grouped by Marriage)

**For wedding planners or users with multiple weddings**

```http
GET /api/v1/guests/all
Authorization: Bearer <token>
```

**Response: 200 OK**
```json
{
  "sites_count": 3,
  "total_guests": 150,
  "data": [
    {
      "site": {
        "id": 1,
        "slug": "marie-jean-2025",
        "couple_names": "Marie & Jean",
        "wedding_date": "2025-06-15"
      },
      "guests": [
        {
          "id": 1,
          "first_name": "Pierre",
          "last_name": "Dupont",
          "full_name": "Pierre Dupont",
          "email": "pierre@example.com",
          "rsvp_status": "confirmed",
          "total_guests": 2
        }
      ],
      "stats": {
        "total": 50,
        "confirmed": 30,
        "pending": 15,
        "declined": 5,
        "maybe": 0,
        "total_attending": 45
      }
    },
    {
      "site": {
        "id": 2,
        "slug": "emma-lucas-2025",
        "couple_names": "Emma & Lucas",
        "wedding_date": "2025-09-20"
      },
      "guests": [...],
      "stats": {...}
    }
  ]
}
```

---

### 3. Get Single Guest

```http
GET /api/v1/guests/:id
Authorization: Bearer <token>
```

**Response: 200 OK**
```json
{
  "id": 1,
  "first_name": "Pierre",
  "last_name": "Dupont",
  "full_name": "Pierre Dupont",
  "email": "pierre@example.com",
  "phone": "+33612345678",
  "rsvp_status": "confirmed",
  "rsvp_at": "2025-01-15T10:30:00Z",
  "dietary_requirements": "vegetarian",
  "notes": "Allergic to nuts",
  "plus_one_allowed": true,
  "plus_one_name": "Sophie Dupont",
  "table_number": 5,
  "total_guests": 2,
  "group_name": "Family",
  "site_id": 1,
  "site_info": {
    "id": 1,
    "slug": "marie-jean-2025",
    "couple_names": "Marie & Jean",
    "wedding_date": "2025-06-15"
  }
}
```

---

### 4. Create Guest

```http
POST /api/v1/sites/:site_id/guests
Content-Type: application/json
Authorization: Bearer <token>

{
  "guest": {
    "first_name": "Pierre",
    "last_name": "Dupont",
    "email": "pierre@example.com",
    "phone": "+33612345678",
    "guest_group_id": 1,
    "dietary_requirements": "vegetarian",
    "notes": "Allergic to nuts",
    "plus_one_allowed": true,
    "plus_one_name": "Sophie Dupont",
    "rsvp_status": "pending",
    "table_number": 5
  }
}
```

**Response: 201 Created**
```json
{
  "id": 1,
  "first_name": "Pierre",
  "last_name": "Dupont",
  ...
}
```

---

### 5. Update Guest

```http
PUT /api/v1/guests/:id
Content-Type: application/json
Authorization: Bearer <token>

{
  "guest": {
    "rsvp_status": "confirmed",
    "dietary_requirements": "vegan",
    "table_number": 3
  }
}
```

**Response: 200 OK**

---

### 6. Delete Guest

```http
DELETE /api/v1/guests/:id
Authorization: Bearer <token>
```

**Response: 204 No Content**

---

### 7. Import Guests from CSV

```http
POST /api/v1/sites/:site_id/guests/import
Content-Type: multipart/form-data
Authorization: Bearer <token>

file: <CSV file>
```

**CSV Format:**
```csv
first_name,last_name,email,phone,dietary_requirements,plus_one_allowed
Pierre,Dupont,pierre@example.com,+33612345678,vegetarian,true
Sophie,Martin,sophie@example.com,+33687654321,,false
```

**Response: 200 OK**
```json
{
  "imported": 45,
  "skipped": 5
}
```

---

### 8. Export Guests to CSV

```http
GET /api/v1/sites/:site_id/guests/export
Authorization: Bearer <token>
```

**Response: 200 OK (CSV file download)**
```
Content-Type: text/csv
Content-Disposition: attachment; filename="guests-marie-jean-2025.csv"
```

---

## TypeScript Types

```typescript
// types/guest.ts

export type RsvpStatus = 'pending' | 'confirmed' | 'declined' | 'maybe';

export interface SiteInfo {
  id: number;
  slug: string;
  couple_names: string;
  wedding_date: string;
}

export interface Guest {
  id: number;
  first_name: string;
  last_name: string;
  full_name: string;
  email: string | null;
  phone: string | null;
  rsvp_status: RsvpStatus;
  rsvp_at: string | null;
  dietary_requirements: string | null;
  notes: string | null;
  plus_one_allowed: boolean;
  plus_one_name: string | null;
  table_number: number | null;
  total_guests: number;
  group_name: string | null;
  site_id: number;
  site_info: SiteInfo;
}

export interface GuestStats {
  total: number;
  confirmed: number;
  pending: number;
  declined: number;
  maybe: number;
  total_attending: number;
}

export interface Pagination {
  current_page: number;
  total_pages: number;
  total_count: number;
  per_page: number;
}

export interface GuestListResponse {
  site: SiteInfo;
  guests: Guest[];
  stats: GuestStats;
  pagination: Pagination;
}

export interface SiteGuests {
  site: SiteInfo;
  guests: Guest[];
  stats: GuestStats;
}

export interface AllGuestsResponse {
  sites_count: number;
  total_guests: number;
  data: SiteGuests[];
}

export interface CreateGuestPayload {
  first_name: string;
  last_name: string;
  email?: string;
  phone?: string;
  guest_group_id?: number;
  dietary_requirements?: string;
  notes?: string;
  plus_one_allowed?: boolean;
  plus_one_name?: string;
  rsvp_status?: RsvpStatus;
  table_number?: number;
}

export interface UpdateGuestPayload extends Partial<CreateGuestPayload> {}
```

---

## API Client Service

```typescript
// services/guestApi.ts

const API_URL = 'http://localhost:3000/api/v1';

interface ApiOptions {
  token: string;
}

export function createGuestApi({ token }: ApiOptions) {
  const headers = {
    'Content-Type': 'application/json',
    'Authorization': `Bearer ${token}`
  };

  return {
    // Get guests for a specific site
    getGuestsBySite(
      siteId: number,
      params?: {
        status?: RsvpStatus;
        q?: string;
        page?: number;
        items?: number;
      }
    ): Promise<GuestListResponse> {
      const searchParams = new URLSearchParams();
      if (params?.status) searchParams.set('status', params.status);
      if (params?.q) searchParams.set('q', params.q);
      if (params?.page) searchParams.set('page', params.page.toString());
      if (params?.items) searchParams.set('items', params.items.toString());

      const query = searchParams.toString();
      const url = `${API_URL}/sites/${siteId}/guests${query ? `?${query}` : ''}`;

      return fetch(url, { headers }).then(r => r.json());
    },

    // Get all guests across all sites (grouped by site)
    getAllGuests(): Promise<AllGuestsResponse> {
      return fetch(`${API_URL}/guests/all`, { headers }).then(r => r.json());
    },

    // Get single guest
    getGuest(guestId: number): Promise<Guest> {
      return fetch(`${API_URL}/guests/${guestId}`, { headers }).then(r => r.json());
    },

    // Create guest
    createGuest(siteId: number, data: CreateGuestPayload): Promise<Guest> {
      return fetch(`${API_URL}/sites/${siteId}/guests`, {
        method: 'POST',
        headers,
        body: JSON.stringify({ guest: data })
      }).then(r => r.json());
    },

    // Update guest
    updateGuest(guestId: number, data: UpdateGuestPayload): Promise<Guest> {
      return fetch(`${API_URL}/guests/${guestId}`, {
        method: 'PUT',
        headers,
        body: JSON.stringify({ guest: data })
      }).then(r => r.json());
    },

    // Delete guest
    deleteGuest(guestId: number): Promise<void> {
      return fetch(`${API_URL}/guests/${guestId}`, {
        method: 'DELETE',
        headers
      }).then(() => undefined);
    },

    // Import guests from CSV
    importGuests(siteId: number, file: File): Promise<{ imported: number; skipped: number }> {
      const formData = new FormData();
      formData.append('file', file);

      return fetch(`${API_URL}/sites/${siteId}/guests/import`, {
        method: 'POST',
        headers: { 'Authorization': `Bearer ${token}` },
        body: formData
      }).then(r => r.json());
    },

    // Export guests to CSV
    exportGuests(siteId: number): Promise<Blob> {
      return fetch(`${API_URL}/sites/${siteId}/guests/export`, {
        headers
      }).then(r => r.blob());
    }
  };
}
```

---

## React Hooks

### useGuestsBySite Hook

```typescript
// hooks/useGuestsBySite.ts

import { useState, useEffect, useCallback } from 'react';
import { createGuestApi, GuestListResponse, RsvpStatus } from '../services/guestApi';

interface UseGuestsBySiteOptions {
  siteId: number;
  token: string;
  initialStatus?: RsvpStatus;
  initialSearch?: string;
}

export function useGuestsBySite({
  siteId,
  token,
  initialStatus,
  initialSearch
}: UseGuestsBySiteOptions) {
  const [data, setData] = useState<GuestListResponse | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [status, setStatus] = useState<RsvpStatus | undefined>(initialStatus);
  const [search, setSearch] = useState(initialSearch || '');
  const [page, setPage] = useState(1);

  const api = createGuestApi({ token });

  const fetchGuests = useCallback(async () => {
    setLoading(true);
    setError(null);

    try {
      const result = await api.getGuestsBySite(siteId, {
        status,
        q: search || undefined,
        page
      });
      setData(result);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to fetch guests');
    } finally {
      setLoading(false);
    }
  }, [siteId, status, search, page]);

  useEffect(() => {
    fetchGuests();
  }, [fetchGuests]);

  const refresh = () => fetchGuests();

  return {
    site: data?.site,
    guests: data?.guests || [],
    stats: data?.stats,
    pagination: data?.pagination,
    loading,
    error,
    status,
    setStatus,
    search,
    setSearch,
    page,
    setPage,
    refresh
  };
}
```

### useAllGuests Hook

```typescript
// hooks/useAllGuests.ts

import { useState, useEffect, useCallback } from 'react';
import { createGuestApi, AllGuestsResponse } from '../services/guestApi';

export function useAllGuests(token: string) {
  const [data, setData] = useState<AllGuestsResponse | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [selectedSiteId, setSelectedSiteId] = useState<number | null>(null);

  const api = createGuestApi({ token });

  const fetchAllGuests = useCallback(async () => {
    setLoading(true);
    setError(null);

    try {
      const result = await api.getAllGuests();
      setData(result);

      // Auto-select first site if none selected
      if (!selectedSiteId && result.data.length > 0) {
        setSelectedSiteId(result.data[0].site.id);
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to fetch guests');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchAllGuests();
  }, [fetchAllGuests]);

  const selectedSite = data?.data.find(d => d.site.id === selectedSiteId);

  return {
    sitesCount: data?.sites_count || 0,
    totalGuests: data?.total_guests || 0,
    sites: data?.data || [],
    selectedSiteId,
    setSelectedSiteId,
    selectedSite,
    loading,
    error,
    refresh: fetchAllGuests
  };
}
```

### useGuestMutations Hook

```typescript
// hooks/useGuestMutations.ts

import { useState } from 'react';
import { createGuestApi, CreateGuestPayload, UpdateGuestPayload, Guest } from '../services/guestApi';

export function useGuestMutations(token: string) {
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const api = createGuestApi({ token });

  const createGuest = async (siteId: number, data: CreateGuestPayload): Promise<Guest | null> => {
    setLoading(true);
    setError(null);

    try {
      const result = await api.createGuest(siteId, data);
      return result;
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to create guest');
      return null;
    } finally {
      setLoading(false);
    }
  };

  const updateGuest = async (guestId: number, data: UpdateGuestPayload): Promise<Guest | null> => {
    setLoading(true);
    setError(null);

    try {
      const result = await api.updateGuest(guestId, data);
      return result;
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to update guest');
      return null;
    } finally {
      setLoading(false);
    }
  };

  const deleteGuest = async (guestId: number): Promise<boolean> => {
    setLoading(true);
    setError(null);

    try {
      await api.deleteGuest(guestId);
      return true;
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to delete guest');
      return false;
    } finally {
      setLoading(false);
    }
  };

  const importGuests = async (siteId: number, file: File) => {
    setLoading(true);
    setError(null);

    try {
      const result = await api.importGuests(siteId, file);
      return result;
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to import guests');
      return null;
    } finally {
      setLoading(false);
    }
  };

  const exportGuests = async (siteId: number, filename: string) => {
    setLoading(true);
    setError(null);

    try {
      const blob = await api.exportGuests(siteId);
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = filename;
      a.click();
      URL.revokeObjectURL(url);
      return true;
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to export guests');
      return false;
    } finally {
      setLoading(false);
    }
  };

  return {
    loading,
    error,
    createGuest,
    updateGuest,
    deleteGuest,
    importGuests,
    exportGuests
  };
}
```

---

## React Components

### Site Selector Component

```tsx
// components/SiteSelector.tsx

import React from 'react';
import { SiteGuests } from '../types/guest';

interface SiteSelectorProps {
  sites: SiteGuests[];
  selectedSiteId: number | null;
  onSelect: (siteId: number) => void;
}

export function SiteSelector({ sites, selectedSiteId, onSelect }: SiteSelectorProps) {
  return (
    <div className="flex flex-wrap gap-2 mb-6">
      {sites.map(({ site, stats }) => (
        <button
          key={site.id}
          onClick={() => onSelect(site.id)}
          className={`
            px-4 py-3 rounded-lg border-2 transition-all
            ${selectedSiteId === site.id
              ? 'border-blue-500 bg-blue-50'
              : 'border-gray-200 hover:border-gray-300'
            }
          `}
        >
          <div className="font-semibold">{site.couple_names}</div>
          <div className="text-sm text-gray-500">
            {new Date(site.wedding_date).toLocaleDateString('fr-FR', {
              day: 'numeric',
              month: 'short',
              year: 'numeric'
            })}
          </div>
          <div className="text-xs text-gray-400 mt-1">
            {stats.total} invités · {stats.confirmed} confirmés
          </div>
        </button>
      ))}
    </div>
  );
}
```

### Guest Stats Component

```tsx
// components/GuestStats.tsx

import React from 'react';
import { GuestStats as GuestStatsType } from '../types/guest';

interface GuestStatsProps {
  stats: GuestStatsType;
}

export function GuestStats({ stats }: GuestStatsProps) {
  const items = [
    { label: 'Total', value: stats.total, color: 'bg-gray-100' },
    { label: 'Confirmés', value: stats.confirmed, color: 'bg-green-100 text-green-800' },
    { label: 'En attente', value: stats.pending, color: 'bg-yellow-100 text-yellow-800' },
    { label: 'Déclinés', value: stats.declined, color: 'bg-red-100 text-red-800' },
    { label: 'Peut-être', value: stats.maybe, color: 'bg-purple-100 text-purple-800' },
    { label: 'Présents', value: stats.total_attending, color: 'bg-blue-100 text-blue-800' }
  ];

  return (
    <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-6 gap-4 mb-6">
      {items.map(item => (
        <div key={item.label} className={`p-4 rounded-lg ${item.color}`}>
          <div className="text-2xl font-bold">{item.value}</div>
          <div className="text-sm">{item.label}</div>
        </div>
      ))}
    </div>
  );
}
```

### Guest Filters Component

```tsx
// components/GuestFilters.tsx

import React from 'react';
import { RsvpStatus } from '../types/guest';

interface GuestFiltersProps {
  status: RsvpStatus | undefined;
  onStatusChange: (status: RsvpStatus | undefined) => void;
  search: string;
  onSearchChange: (search: string) => void;
}

export function GuestFilters({
  status,
  onStatusChange,
  search,
  onSearchChange
}: GuestFiltersProps) {
  const statuses: { value: RsvpStatus | undefined; label: string }[] = [
    { value: undefined, label: 'Tous' },
    { value: 'pending', label: 'En attente' },
    { value: 'confirmed', label: 'Confirmés' },
    { value: 'declined', label: 'Déclinés' },
    { value: 'maybe', label: 'Peut-être' }
  ];

  return (
    <div className="flex flex-col md:flex-row gap-4 mb-6">
      {/* Search */}
      <div className="flex-1">
        <input
          type="text"
          placeholder="Rechercher par nom ou email..."
          value={search}
          onChange={(e) => onSearchChange(e.target.value)}
          className="w-full px-4 py-2 border rounded-lg focus:ring-2 focus:ring-blue-500"
        />
      </div>

      {/* Status Filter */}
      <div className="flex gap-2">
        {statuses.map(s => (
          <button
            key={s.value || 'all'}
            onClick={() => onStatusChange(s.value)}
            className={`
              px-3 py-2 rounded-lg text-sm transition-colors
              ${status === s.value
                ? 'bg-blue-500 text-white'
                : 'bg-gray-100 hover:bg-gray-200'
              }
            `}
          >
            {s.label}
          </button>
        ))}
      </div>
    </div>
  );
}
```

### Guest Table Component

```tsx
// components/GuestTable.tsx

import React from 'react';
import { Guest, RsvpStatus } from '../types/guest';

interface GuestTableProps {
  guests: Guest[];
  showSite?: boolean;
  onEdit: (guest: Guest) => void;
  onDelete: (guest: Guest) => void;
  onStatusChange: (guest: Guest, status: RsvpStatus) => void;
}

const statusColors: Record<RsvpStatus, string> = {
  pending: 'bg-yellow-100 text-yellow-800',
  confirmed: 'bg-green-100 text-green-800',
  declined: 'bg-red-100 text-red-800',
  maybe: 'bg-purple-100 text-purple-800'
};

const statusLabels: Record<RsvpStatus, string> = {
  pending: 'En attente',
  confirmed: 'Confirmé',
  declined: 'Décliné',
  maybe: 'Peut-être'
};

export function GuestTable({
  guests,
  showSite = false,
  onEdit,
  onDelete,
  onStatusChange
}: GuestTableProps) {
  return (
    <div className="overflow-x-auto">
      <table className="w-full border-collapse">
        <thead>
          <tr className="bg-gray-50 border-b">
            <th className="text-left p-4 font-medium">Nom</th>
            <th className="text-left p-4 font-medium">Email</th>
            {showSite && <th className="text-left p-4 font-medium">Mariage</th>}
            <th className="text-left p-4 font-medium">Statut</th>
            <th className="text-left p-4 font-medium">+1</th>
            <th className="text-left p-4 font-medium">Table</th>
            <th className="text-left p-4 font-medium">Régime</th>
            <th className="text-right p-4 font-medium">Actions</th>
          </tr>
        </thead>
        <tbody>
          {guests.map(guest => (
            <tr key={guest.id} className="border-b hover:bg-gray-50">
              <td className="p-4">
                <div className="font-medium">{guest.full_name}</div>
                {guest.group_name && (
                  <div className="text-xs text-gray-500">{guest.group_name}</div>
                )}
              </td>
              <td className="p-4">
                {guest.email && (
                  <a href={`mailto:${guest.email}`} className="text-blue-600 hover:underline">
                    {guest.email}
                  </a>
                )}
              </td>
              {showSite && (
                <td className="p-4">
                  <div className="text-sm">{guest.site_info.couple_names}</div>
                  <div className="text-xs text-gray-500">
                    {new Date(guest.site_info.wedding_date).toLocaleDateString('fr-FR')}
                  </div>
                </td>
              )}
              <td className="p-4">
                <select
                  value={guest.rsvp_status}
                  onChange={(e) => onStatusChange(guest, e.target.value as RsvpStatus)}
                  className={`px-2 py-1 rounded text-sm ${statusColors[guest.rsvp_status]}`}
                >
                  {Object.entries(statusLabels).map(([value, label]) => (
                    <option key={value} value={value}>{label}</option>
                  ))}
                </select>
              </td>
              <td className="p-4">
                {guest.plus_one_allowed ? (
                  <div>
                    <span className="text-green-600">Oui</span>
                    {guest.plus_one_name && (
                      <div className="text-xs text-gray-500">{guest.plus_one_name}</div>
                    )}
                  </div>
                ) : (
                  <span className="text-gray-400">Non</span>
                )}
              </td>
              <td className="p-4">
                {guest.table_number || '-'}
              </td>
              <td className="p-4 text-sm text-gray-600">
                {guest.dietary_requirements || '-'}
              </td>
              <td className="p-4 text-right">
                <button
                  onClick={() => onEdit(guest)}
                  className="text-blue-600 hover:underline mr-3"
                >
                  Modifier
                </button>
                <button
                  onClick={() => onDelete(guest)}
                  className="text-red-600 hover:underline"
                >
                  Supprimer
                </button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>

      {guests.length === 0 && (
        <div className="text-center py-12 text-gray-500">
          Aucun invité trouvé
        </div>
      )}
    </div>
  );
}
```

### Guest Form Modal

```tsx
// components/GuestFormModal.tsx

import React, { useState, useEffect } from 'react';
import { Guest, CreateGuestPayload, RsvpStatus } from '../types/guest';

interface GuestFormModalProps {
  guest?: Guest | null;
  isOpen: boolean;
  onClose: () => void;
  onSubmit: (data: CreateGuestPayload) => Promise<void>;
}

export function GuestFormModal({ guest, isOpen, onClose, onSubmit }: GuestFormModalProps) {
  const [formData, setFormData] = useState<CreateGuestPayload>({
    first_name: '',
    last_name: '',
    email: '',
    phone: '',
    dietary_requirements: '',
    notes: '',
    plus_one_allowed: false,
    plus_one_name: '',
    rsvp_status: 'pending',
    table_number: undefined
  });
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    if (guest) {
      setFormData({
        first_name: guest.first_name,
        last_name: guest.last_name,
        email: guest.email || '',
        phone: guest.phone || '',
        dietary_requirements: guest.dietary_requirements || '',
        notes: guest.notes || '',
        plus_one_allowed: guest.plus_one_allowed,
        plus_one_name: guest.plus_one_name || '',
        rsvp_status: guest.rsvp_status,
        table_number: guest.table_number || undefined
      });
    } else {
      setFormData({
        first_name: '',
        last_name: '',
        email: '',
        phone: '',
        dietary_requirements: '',
        notes: '',
        plus_one_allowed: false,
        plus_one_name: '',
        rsvp_status: 'pending',
        table_number: undefined
      });
    }
  }, [guest]);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    try {
      await onSubmit(formData);
      onClose();
    } finally {
      setLoading(false);
    }
  };

  if (!isOpen) return null;

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div className="bg-white rounded-xl p-6 w-full max-w-lg max-h-[90vh] overflow-y-auto">
        <h2 className="text-xl font-bold mb-6">
          {guest ? 'Modifier l\'invité' : 'Ajouter un invité'}
        </h2>

        <form onSubmit={handleSubmit} className="space-y-4">
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="block text-sm font-medium mb-1">Prénom *</label>
              <input
                type="text"
                required
                value={formData.first_name}
                onChange={(e) => setFormData({ ...formData, first_name: e.target.value })}
                className="w-full px-3 py-2 border rounded-lg"
              />
            </div>
            <div>
              <label className="block text-sm font-medium mb-1">Nom *</label>
              <input
                type="text"
                required
                value={formData.last_name}
                onChange={(e) => setFormData({ ...formData, last_name: e.target.value })}
                className="w-full px-3 py-2 border rounded-lg"
              />
            </div>
          </div>

          <div>
            <label className="block text-sm font-medium mb-1">Email</label>
            <input
              type="email"
              value={formData.email}
              onChange={(e) => setFormData({ ...formData, email: e.target.value })}
              className="w-full px-3 py-2 border rounded-lg"
            />
          </div>

          <div>
            <label className="block text-sm font-medium mb-1">Téléphone</label>
            <input
              type="tel"
              value={formData.phone}
              onChange={(e) => setFormData({ ...formData, phone: e.target.value })}
              className="w-full px-3 py-2 border rounded-lg"
            />
          </div>

          <div>
            <label className="block text-sm font-medium mb-1">Statut RSVP</label>
            <select
              value={formData.rsvp_status}
              onChange={(e) => setFormData({ ...formData, rsvp_status: e.target.value as RsvpStatus })}
              className="w-full px-3 py-2 border rounded-lg"
            >
              <option value="pending">En attente</option>
              <option value="confirmed">Confirmé</option>
              <option value="declined">Décliné</option>
              <option value="maybe">Peut-être</option>
            </select>
          </div>

          <div>
            <label className="block text-sm font-medium mb-1">Régime alimentaire</label>
            <input
              type="text"
              value={formData.dietary_requirements}
              onChange={(e) => setFormData({ ...formData, dietary_requirements: e.target.value })}
              placeholder="ex: végétarien, sans gluten..."
              className="w-full px-3 py-2 border rounded-lg"
            />
          </div>

          <div>
            <label className="block text-sm font-medium mb-1">Numéro de table</label>
            <input
              type="number"
              value={formData.table_number || ''}
              onChange={(e) => setFormData({ ...formData, table_number: e.target.value ? parseInt(e.target.value) : undefined })}
              className="w-full px-3 py-2 border rounded-lg"
            />
          </div>

          <div className="flex items-center gap-2">
            <input
              type="checkbox"
              id="plus_one"
              checked={formData.plus_one_allowed}
              onChange={(e) => setFormData({ ...formData, plus_one_allowed: e.target.checked })}
              className="w-4 h-4"
            />
            <label htmlFor="plus_one" className="text-sm font-medium">+1 autorisé</label>
          </div>

          {formData.plus_one_allowed && (
            <div>
              <label className="block text-sm font-medium mb-1">Nom du +1</label>
              <input
                type="text"
                value={formData.plus_one_name}
                onChange={(e) => setFormData({ ...formData, plus_one_name: e.target.value })}
                className="w-full px-3 py-2 border rounded-lg"
              />
            </div>
          )}

          <div>
            <label className="block text-sm font-medium mb-1">Notes</label>
            <textarea
              value={formData.notes}
              onChange={(e) => setFormData({ ...formData, notes: e.target.value })}
              rows={3}
              className="w-full px-3 py-2 border rounded-lg"
            />
          </div>

          <div className="flex gap-3 pt-4">
            <button
              type="button"
              onClick={onClose}
              className="flex-1 px-4 py-2 border rounded-lg hover:bg-gray-50"
            >
              Annuler
            </button>
            <button
              type="submit"
              disabled={loading}
              className="flex-1 px-4 py-2 bg-blue-500 text-white rounded-lg hover:bg-blue-600 disabled:opacity-50"
            >
              {loading ? 'Enregistrement...' : (guest ? 'Modifier' : 'Ajouter')}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
```

### Full Guest Management Page

```tsx
// pages/GuestManagement.tsx

import React, { useState } from 'react';
import { useAllGuests } from '../hooks/useAllGuests';
import { useGuestMutations } from '../hooks/useGuestMutations';
import { SiteSelector } from '../components/SiteSelector';
import { GuestStats } from '../components/GuestStats';
import { GuestFilters } from '../components/GuestFilters';
import { GuestTable } from '../components/GuestTable';
import { GuestFormModal } from '../components/GuestFormModal';
import { Guest, RsvpStatus, CreateGuestPayload } from '../types/guest';

interface GuestManagementProps {
  token: string;
}

export function GuestManagement({ token }: GuestManagementProps) {
  const {
    sites,
    selectedSiteId,
    setSelectedSiteId,
    selectedSite,
    loading,
    error,
    sitesCount,
    totalGuests,
    refresh
  } = useAllGuests(token);

  const mutations = useGuestMutations(token);

  const [status, setStatus] = useState<RsvpStatus | undefined>();
  const [search, setSearch] = useState('');
  const [modalOpen, setModalOpen] = useState(false);
  const [editingGuest, setEditingGuest] = useState<Guest | null>(null);

  // Filter guests locally
  const filteredGuests = selectedSite?.guests.filter(guest => {
    if (status && guest.rsvp_status !== status) return false;
    if (search) {
      const searchLower = search.toLowerCase();
      return (
        guest.first_name.toLowerCase().includes(searchLower) ||
        guest.last_name.toLowerCase().includes(searchLower) ||
        guest.email?.toLowerCase().includes(searchLower)
      );
    }
    return true;
  }) || [];

  const handleAddGuest = () => {
    setEditingGuest(null);
    setModalOpen(true);
  };

  const handleEditGuest = (guest: Guest) => {
    setEditingGuest(guest);
    setModalOpen(true);
  };

  const handleDeleteGuest = async (guest: Guest) => {
    if (confirm(`Supprimer ${guest.full_name} ?`)) {
      await mutations.deleteGuest(guest.id);
      refresh();
    }
  };

  const handleStatusChange = async (guest: Guest, newStatus: RsvpStatus) => {
    await mutations.updateGuest(guest.id, { rsvp_status: newStatus });
    refresh();
  };

  const handleFormSubmit = async (data: CreateGuestPayload) => {
    if (editingGuest) {
      await mutations.updateGuest(editingGuest.id, data);
    } else if (selectedSiteId) {
      await mutations.createGuest(selectedSiteId, data);
    }
    refresh();
  };

  const handleImport = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file && selectedSiteId) {
      const result = await mutations.importGuests(selectedSiteId, file);
      if (result) {
        alert(`${result.imported} invités importés, ${result.skipped} ignorés`);
        refresh();
      }
    }
  };

  const handleExport = () => {
    if (selectedSiteId && selectedSite) {
      mutations.exportGuests(selectedSiteId, `invites-${selectedSite.site.slug}.csv`);
    }
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-blue-500" />
      </div>
    );
  }

  if (error) {
    return (
      <div className="bg-red-50 text-red-600 p-4 rounded-lg">
        Erreur: {error}
      </div>
    );
  }

  return (
    <div className="p-6">
      {/* Header */}
      <div className="flex justify-between items-center mb-6">
        <div>
          <h1 className="text-2xl font-bold">Gestion des invités</h1>
          <p className="text-gray-500">
            {sitesCount} mariage{sitesCount > 1 ? 's' : ''} · {totalGuests} invités au total
          </p>
        </div>
        <div className="flex gap-3">
          <label className="px-4 py-2 border rounded-lg cursor-pointer hover:bg-gray-50">
            Importer CSV
            <input type="file" accept=".csv" onChange={handleImport} className="hidden" />
          </label>
          <button
            onClick={handleExport}
            className="px-4 py-2 border rounded-lg hover:bg-gray-50"
          >
            Exporter CSV
          </button>
          <button
            onClick={handleAddGuest}
            className="px-4 py-2 bg-blue-500 text-white rounded-lg hover:bg-blue-600"
          >
            + Ajouter un invité
          </button>
        </div>
      </div>

      {/* Site Selector */}
      {sites.length > 1 && (
        <SiteSelector
          sites={sites}
          selectedSiteId={selectedSiteId}
          onSelect={setSelectedSiteId}
        />
      )}

      {/* Stats */}
      {selectedSite && <GuestStats stats={selectedSite.stats} />}

      {/* Filters */}
      <GuestFilters
        status={status}
        onStatusChange={setStatus}
        search={search}
        onSearchChange={setSearch}
      />

      {/* Table */}
      <div className="bg-white rounded-xl shadow">
        <GuestTable
          guests={filteredGuests}
          showSite={false}
          onEdit={handleEditGuest}
          onDelete={handleDeleteGuest}
          onStatusChange={handleStatusChange}
        />
      </div>

      {/* Modal */}
      <GuestFormModal
        guest={editingGuest}
        isOpen={modalOpen}
        onClose={() => setModalOpen(false)}
        onSubmit={handleFormSubmit}
      />
    </div>
  );
}
```

---

## Vue.js Composables

### useGuestsBySite Composable

```typescript
// composables/useGuestsBySite.ts

import { ref, computed, watch } from 'vue';
import { createGuestApi, GuestListResponse, RsvpStatus } from '../services/guestApi';

export function useGuestsBySite(siteId: number, token: string) {
  const data = ref<GuestListResponse | null>(null);
  const loading = ref(true);
  const error = ref<string | null>(null);
  const status = ref<RsvpStatus | undefined>();
  const search = ref('');
  const page = ref(1);

  const api = createGuestApi({ token });

  const fetchGuests = async () => {
    loading.value = true;
    error.value = null;

    try {
      data.value = await api.getGuestsBySite(siteId, {
        status: status.value,
        q: search.value || undefined,
        page: page.value
      });
    } catch (err) {
      error.value = err instanceof Error ? err.message : 'Failed to fetch guests';
    } finally {
      loading.value = false;
    }
  };

  watch([status, search, page], fetchGuests, { immediate: true });

  return {
    site: computed(() => data.value?.site),
    guests: computed(() => data.value?.guests || []),
    stats: computed(() => data.value?.stats),
    pagination: computed(() => data.value?.pagination),
    loading,
    error,
    status,
    search,
    page,
    refresh: fetchGuests
  };
}
```

### useAllGuests Composable

```typescript
// composables/useAllGuests.ts

import { ref, computed, onMounted } from 'vue';
import { createGuestApi, AllGuestsResponse } from '../services/guestApi';

export function useAllGuests(token: string) {
  const data = ref<AllGuestsResponse | null>(null);
  const loading = ref(true);
  const error = ref<string | null>(null);
  const selectedSiteId = ref<number | null>(null);

  const api = createGuestApi({ token });

  const fetchAllGuests = async () => {
    loading.value = true;
    error.value = null;

    try {
      data.value = await api.getAllGuests();

      if (!selectedSiteId.value && data.value.data.length > 0) {
        selectedSiteId.value = data.value.data[0].site.id;
      }
    } catch (err) {
      error.value = err instanceof Error ? err.message : 'Failed to fetch guests';
    } finally {
      loading.value = false;
    }
  };

  onMounted(fetchAllGuests);

  return {
    sitesCount: computed(() => data.value?.sites_count || 0),
    totalGuests: computed(() => data.value?.total_guests || 0),
    sites: computed(() => data.value?.data || []),
    selectedSiteId,
    selectedSite: computed(() => data.value?.data.find(d => d.site.id === selectedSiteId.value)),
    loading,
    error,
    refresh: fetchAllGuests
  };
}
```

---

## Summary

### Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/api/v1/sites/:site_id/guests` | GET | List guests for a specific site/marriage |
| `/api/v1/guests/all` | GET | List all guests grouped by site |
| `/api/v1/guests/:id` | GET | Get single guest |
| `/api/v1/sites/:site_id/guests` | POST | Create guest |
| `/api/v1/guests/:id` | PUT | Update guest |
| `/api/v1/guests/:id` | DELETE | Delete guest |
| `/api/v1/sites/:site_id/guests/import` | POST | Import from CSV |
| `/api/v1/sites/:site_id/guests/export` | GET | Export to CSV |

### Key Features

1. **Site-based organization**: All guests belong to a specific site (marriage)
2. **Multi-site support**: `/guests/all` endpoint for wedding planners
3. **Stats per site**: Total, confirmed, pending, declined, maybe, total attending
4. **Filtering**: By RSVP status, search by name/email
5. **Pagination**: Built-in pagination support
6. **Import/Export**: CSV support for bulk operations
