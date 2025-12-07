# Frontend AI Integration Specification

## Overview

This document provides complete frontend integration specifications for the AI-powered wedding site builder with live preview functionality similar to Bolt.new/Lovable.

---

## Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           FRONTEND APPLICATION                               │
│  ┌────────────────────────────────┐  ┌────────────────────────────────────┐ │
│  │        EDITOR PANEL            │  │        LIVE PREVIEW PANEL          │ │
│  │  ┌──────────────────────────┐  │  │  ┌──────────────────────────────┐  │ │
│  │  │   AI Chat Interface      │  │  │  │   Wedding Site Preview       │  │ │
│  │  │   "Make the story..."    │  │  │  │   (iframe or component)      │  │ │
│  │  │                          │  │  │  │                              │  │ │
│  │  │   [AI typing...]         │  │  │  │   Story: We met...          │  │ │
│  │  │                          │  │  │  │   (updates in real-time)     │  │ │
│  │  └──────────────────────────┘  │  │  └──────────────────────────────┘  │ │
│  │                                │  │                                    │ │
│  │  Field Controls:               │  │  Colors/fonts update               │ │
│  │  [Generate Story] [Refine]     │  │  as AI responds                    │ │
│  └────────────────────────────────┘  └────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────────────────┘
                                    │
                        WebSocket (ActionCable)
                                    │
                                    ▼
                            Rails API Backend
```

---

## API Endpoints

### Base URL
```
http://localhost:3000/api/v1
```

### Authentication
All endpoints require JWT authentication via header:
```
Authorization: Bearer <token>
```

---

## REST API Endpoints

### 1. Generate Content (Async - WebSocket Response)

**Triggers AI generation with streaming response via WebSocket**

```http
POST /api/v1/sites/:site_id/ai/generate
Content-Type: application/json
Authorization: Bearer <token>

{
  "type": "story" | "message" | "design" | "faqs",
  "context": {
    "tone": "romantic" | "casual" | "formal",
    "additional_info": "We met in Paris in 2020...",
    "style_preference": "modern and vibrant",
    "count": 5  // for FAQs
  },
  "stream": true
}
```

**Response: 202 Accepted**
```json
{
  "status": "processing",
  "message": "Generation started. Listen to WebSocket for updates.",
  "channel": "site_generation_123"
}
```

### 2. Generate Content (Sync - Direct Response)

**For simple generation without WebSocket**

```http
POST /api/v1/sites/:site_id/ai/generate-sync
Content-Type: application/json
Authorization: Bearer <token>

{
  "type": "story" | "message" | "design" | "faqs",
  "context": {
    "tone": "romantic"
  }
}
```

**Response: 200 OK**
```json
{
  "status": "complete",
  "type": "story",
  "result": "We first met on a beautiful spring day..."
}
```

### 3. AI Chat (Conversational)

**Send natural language prompts to AI**

```http
POST /api/v1/sites/:site_id/ai/chat
Content-Type: application/json
Authorization: Bearer <token>

{
  "message": "Make the colors more vibrant and modern",
  "target_field": "design"  // optional, auto-detected if not provided
}
```

**Response: 202 Accepted**
```json
{
  "status": "processing",
  "message": "Chat message received. Listen to WebSocket for response.",
  "channel": "live_preview_123"
}
```

### 4. Refine Content

**Improve existing content with specific instructions**

```http
POST /api/v1/sites/:site_id/ai/refine
Content-Type: application/json
Authorization: Bearer <token>

{
  "field": "story",
  "current_content": "We met in Paris...",
  "instructions": "Add more details about our first date and make it more romantic"
}
```

**Response: 202 Accepted**
```json
{
  "status": "processing",
  "message": "Refinement started. Listen to WebSocket for updates.",
  "channel": "site_generation_123"
}
```

### 5. Get Suggestions

**Quick AI suggestions for a field**

```http
POST /api/v1/sites/:site_id/ai/suggest
Content-Type: application/json
Authorization: Bearer <token>

{
  "field": "design",
  "context": {
    "style_preference": "bohemian"
  }
}
```

**Response: 200 OK**
```json
{
  "field": "design",
  "suggestion": {
    "colors": {
      "primary": "#8B4513",
      "secondary": "#FAF0E6",
      "accent": "#DEB887"
    },
    "fonts": {
      "heading": "Amatic SC",
      "body": "Quicksand"
    },
    "reasoning": "Earthy tones and handwritten fonts create a warm bohemian atmosphere"
  }
}
```

### 6. Get Conversation History

```http
GET /api/v1/sites/:site_id/ai/conversations
Authorization: Bearer <token>
```

**Response: 200 OK**
```json
{
  "conversations": [
    {
      "id": 1,
      "role": "user",
      "content": "Make the colors more vibrant",
      "target_field": "design",
      "created_at": "2025-01-15T10:30:00Z"
    },
    {
      "id": 2,
      "role": "assistant",
      "content": "I've updated your color palette with more vibrant tones...",
      "target_field": "design",
      "created_at": "2025-01-15T10:30:05Z"
    }
  ]
}
```

### 7. Get Wizard Progress

```http
GET /api/v1/sites/:site_id/wizard
Authorization: Bearer <token>
```

**Response: 200 OK**
```json
{
  "steps": [
    {
      "name": "basics",
      "index": 0,
      "fields": ["partner1_name", "partner2_name", "wedding_date", "wedding_time"],
      "ai_enabled": false,
      "completed": true,
      "required": true
    },
    {
      "name": "story",
      "index": 2,
      "fields": ["story"],
      "ai_enabled": true,
      "completed": false,
      "required": false
    }
  ],
  "current_step": {
    "name": "story",
    "index": 2,
    "ai_enabled": true,
    "completed": false
  },
  "progress": {
    "completed": 2,
    "total": 10,
    "percentage": 20
  }
}
```

---

## WebSocket Integration

### Connection Setup

```javascript
import { createConsumer } from "@rails/actioncable";

// Connect with JWT token
const cable = createConsumer(
  `ws://localhost:3000/cable?token=${jwtToken}`
);
```

### Site Generation Channel

**Used for async content generation and refinement**

```javascript
const siteGeneration = cable.subscriptions.create(
  { channel: "SiteGenerationChannel", site_id: siteId },
  {
    connected() {
      console.log("Connected to site generation channel");
    },

    disconnected() {
      console.log("Disconnected from site generation channel");
    },

    received(data) {
      switch (data.type) {
        case "progress":
          // { type: "progress", message: "Starting story generation...", percentage: 0 }
          handleProgress(data.message, data.percentage);
          break;

        case "chunk":
          // { type: "chunk", content: "We ", field: "story", timestamp: 1234567890.123 }
          handleStreamChunk(data.content, data.field);
          break;

        case "complete":
          // { type: "complete", result: "Full content here...", field: "story" }
          handleGenerationComplete(data.result, data.field);
          break;

        case "error":
          // { type: "error", message: "Error message" }
          handleError(data.message);
          break;
      }
    },

    // Trigger generation from WebSocket
    generate(type, context = {}) {
      this.perform("generate", { type, context });
    },

    // Trigger refinement from WebSocket
    refine(field, currentContent, instructions) {
      this.perform("refine", { field, current_content: currentContent, instructions });
    }
  }
);
```

### Live Preview Channel

**Used for real-time chat interface like Bolt.new/Lovable**

```javascript
const livePreview = cable.subscriptions.create(
  { channel: "LivePreviewChannel", site_id: siteId },
  {
    connected() {
      console.log("Connected to live preview");
    },

    received(data) {
      switch (data.type) {
        case "site_state":
          // Full site state on initial connection
          // { type: "site_state", site: { story: "...", colors: {...}, ... } }
          initializePreview(data.site);
          break;

        case "ai_typing":
          // AI is processing
          // { type: "ai_typing", field: "story", cursor: true }
          showTypingIndicator(data.field);
          break;

        case "ai_chunk":
          // Streaming text chunk
          // { type: "ai_chunk", content: "We ", field: "story", timestamp: 1234.56 }
          appendToField(data.field, data.content);
          break;

        case "field_complete":
          // Field finished updating
          // { type: "field_complete", field: "story", value: "Full story..." }
          finalizeField(data.field, data.value);
          hideTypingIndicator(data.field);
          break;

        case "design_update":
          // Colors/fonts changed
          // { type: "design_update", colors: { primary: "#123" }, fonts: {...} }
          updatePreviewStyles(data.colors, data.fonts);
          break;

        case "ai_complete":
          // AI finished responding
          hideAllTypingIndicators();
          break;

        case "ai_error":
          // { type: "ai_error", message: "Error message" }
          showError(data.message);
          hideAllTypingIndicators();
          break;
      }
    },

    // Send a chat message/prompt
    prompt(message, targetField = null) {
      this.perform("prompt", { message, field: targetField });
    },

    // Manually update a field (user typing)
    updateField(field, value) {
      this.perform("update_field", { field, value });
    }
  }
);

// Usage examples:
livePreview.prompt("Make the story more romantic and add how we met in Paris");
livePreview.prompt("Use warmer colors", "design");
livePreview.updateField("story", "Our story begins...");
```

---

## React Integration Example

### useLivePreview Hook

```typescript
// hooks/useLivePreview.ts
import { useEffect, useState, useCallback, useRef } from 'react';
import { createConsumer, Subscription } from '@rails/actioncable';

interface Site {
  id: number;
  slug: string;
  partner1_name: string;
  partner2_name: string;
  wedding_date: string;
  story: string;
  message: string;
  custom_colors: { primary: string; secondary: string; accent: string };
  custom_fonts: { heading: string; body: string };
}

interface UseLivePreviewReturn {
  site: Site | null;
  aiTyping: string | null;
  streamingContent: Record<string, string>;
  isConnected: boolean;
  sendPrompt: (message: string, field?: string) => void;
  updateField: (field: string, value: string) => void;
}

export function useLivePreview(siteId: number, token: string): UseLivePreviewReturn {
  const [site, setSite] = useState<Site | null>(null);
  const [aiTyping, setAiTyping] = useState<string | null>(null);
  const [streamingContent, setStreamingContent] = useState<Record<string, string>>({});
  const [isConnected, setIsConnected] = useState(false);

  const subscriptionRef = useRef<Subscription | null>(null);

  useEffect(() => {
    const cable = createConsumer(`ws://localhost:3000/cable?token=${token}`);

    subscriptionRef.current = cable.subscriptions.create(
      { channel: "LivePreviewChannel", site_id: siteId },
      {
        connected() {
          setIsConnected(true);
        },

        disconnected() {
          setIsConnected(false);
        },

        received(data: any) {
          switch (data.type) {
            case 'site_state':
              setSite(data.site);
              break;

            case 'ai_typing':
              setAiTyping(data.field);
              setStreamingContent(prev => ({ ...prev, [data.field]: '' }));
              break;

            case 'ai_chunk':
              setStreamingContent(prev => ({
                ...prev,
                [data.field]: (prev[data.field] || '') + data.content
              }));
              break;

            case 'field_complete':
              setSite(prev => prev ? { ...prev, [data.field]: data.value } : prev);
              setStreamingContent(prev => {
                const { [data.field]: _, ...rest } = prev;
                return rest;
              });
              break;

            case 'design_update':
              setSite(prev => prev ? {
                ...prev,
                custom_colors: data.colors,
                custom_fonts: data.fonts
              } : prev);
              break;

            case 'ai_complete':
              setAiTyping(null);
              break;

            case 'ai_error':
              setAiTyping(null);
              console.error('AI Error:', data.message);
              break;
          }
        }
      }
    );

    return () => {
      subscriptionRef.current?.unsubscribe();
    };
  }, [siteId, token]);

  const sendPrompt = useCallback((message: string, field?: string) => {
    subscriptionRef.current?.perform('prompt', { message, field });
  }, []);

  const updateField = useCallback((field: string, value: string) => {
    subscriptionRef.current?.perform('update_field', { field, value });
  }, []);

  return { site, aiTyping, streamingContent, isConnected, sendPrompt, updateField };
}
```

### useSiteGeneration Hook

```typescript
// hooks/useSiteGeneration.ts
import { useEffect, useState, useCallback, useRef } from 'react';
import { createConsumer, Subscription } from '@rails/actioncable';

interface GenerationState {
  isGenerating: boolean;
  currentField: string | null;
  progress: number;
  streamedContent: string;
  error: string | null;
}

export function useSiteGeneration(siteId: number, token: string) {
  const [state, setState] = useState<GenerationState>({
    isGenerating: false,
    currentField: null,
    progress: 0,
    streamedContent: '',
    error: null
  });

  const subscriptionRef = useRef<Subscription | null>(null);

  useEffect(() => {
    const cable = createConsumer(`ws://localhost:3000/cable?token=${token}`);

    subscriptionRef.current = cable.subscriptions.create(
      { channel: "SiteGenerationChannel", site_id: siteId },
      {
        received(data: any) {
          switch (data.type) {
            case 'progress':
              setState(prev => ({
                ...prev,
                isGenerating: true,
                progress: data.percentage
              }));
              break;

            case 'chunk':
              setState(prev => ({
                ...prev,
                currentField: data.field,
                streamedContent: prev.streamedContent + data.content
              }));
              break;

            case 'complete':
              setState(prev => ({
                ...prev,
                isGenerating: false,
                progress: 100,
                streamedContent: ''
              }));
              break;

            case 'error':
              setState(prev => ({
                ...prev,
                isGenerating: false,
                error: data.message
              }));
              break;
          }
        }
      }
    );

    return () => {
      subscriptionRef.current?.unsubscribe();
    };
  }, [siteId, token]);

  const generate = useCallback((type: string, context: Record<string, any> = {}) => {
    setState(prev => ({
      ...prev,
      isGenerating: true,
      currentField: type,
      streamedContent: '',
      error: null
    }));
    subscriptionRef.current?.perform('generate', { type, context });
  }, []);

  const refine = useCallback((field: string, currentContent: string, instructions: string) => {
    setState(prev => ({
      ...prev,
      isGenerating: true,
      currentField: field,
      streamedContent: '',
      error: null
    }));
    subscriptionRef.current?.perform('refine', { field, current_content: currentContent, instructions });
  }, []);

  return { ...state, generate, refine };
}
```

### AI Chat Component Example

```tsx
// components/AiChat.tsx
import React, { useState, useRef, useEffect } from 'react';
import { useLivePreview } from '../hooks/useLivePreview';

interface Message {
  role: 'user' | 'assistant';
  content: string;
  field?: string;
}

interface AiChatProps {
  siteId: number;
  token: string;
}

export function AiChat({ siteId, token }: AiChatProps) {
  const { site, aiTyping, streamingContent, sendPrompt } = useLivePreview(siteId, token);
  const [messages, setMessages] = useState<Message[]>([]);
  const [input, setInput] = useState('');
  const messagesEndRef = useRef<HTMLDivElement>(null);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!input.trim()) return;

    setMessages(prev => [...prev, { role: 'user', content: input }]);
    sendPrompt(input);
    setInput('');
  };

  // Add streaming content as temporary assistant message
  const displayMessages = [...messages];
  if (aiTyping && streamingContent[aiTyping]) {
    displayMessages.push({
      role: 'assistant',
      content: streamingContent[aiTyping],
      field: aiTyping
    });
  }

  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [displayMessages]);

  return (
    <div className="flex flex-col h-full">
      <div className="flex-1 overflow-y-auto p-4 space-y-4">
        {displayMessages.map((msg, i) => (
          <div
            key={i}
            className={`p-3 rounded-lg ${
              msg.role === 'user'
                ? 'bg-blue-100 ml-8'
                : 'bg-gray-100 mr-8'
            }`}
          >
            {msg.content}
            {msg.field && (
              <span className="text-xs text-gray-500 ml-2">
                → {msg.field}
              </span>
            )}
          </div>
        ))}
        {aiTyping && !streamingContent[aiTyping] && (
          <div className="bg-gray-100 p-3 rounded-lg mr-8">
            <span className="animate-pulse">AI is thinking...</span>
          </div>
        )}
        <div ref={messagesEndRef} />
      </div>

      <form onSubmit={handleSubmit} className="p-4 border-t">
        <div className="flex gap-2">
          <input
            type="text"
            value={input}
            onChange={(e) => setInput(e.target.value)}
            placeholder="Ask AI to help with your wedding site..."
            className="flex-1 p-2 border rounded"
            disabled={!!aiTyping}
          />
          <button
            type="submit"
            disabled={!!aiTyping || !input.trim()}
            className="px-4 py-2 bg-blue-500 text-white rounded disabled:opacity-50"
          >
            Send
          </button>
        </div>
        <div className="mt-2 text-sm text-gray-500">
          Try: "Make the story more romantic" or "Use warmer colors"
        </div>
      </form>
    </div>
  );
}
```

### Live Preview Component Example

```tsx
// components/LivePreview.tsx
import React from 'react';
import { useLivePreview } from '../hooks/useLivePreview';

interface LivePreviewProps {
  siteId: number;
  token: string;
}

export function LivePreview({ siteId, token }: LivePreviewProps) {
  const { site, aiTyping, streamingContent } = useLivePreview(siteId, token);

  if (!site) {
    return <div className="flex items-center justify-center h-full">Loading preview...</div>;
  }

  const getFieldContent = (field: string) => {
    if (streamingContent[field]) {
      return streamingContent[field];
    }
    return site[field as keyof typeof site];
  };

  const colors = site.custom_colors || { primary: '#2C3E50', secondary: '#ECF0F1', accent: '#C9A959' };
  const fonts = site.custom_fonts || { heading: 'Playfair Display', body: 'Lato' };

  return (
    <div
      className="h-full overflow-auto"
      style={{
        '--color-primary': colors.primary,
        '--color-secondary': colors.secondary,
        '--color-accent': colors.accent,
        '--font-heading': fonts.heading,
        '--font-body': fonts.body,
        fontFamily: fonts.body
      } as React.CSSProperties}
    >
      {/* Header */}
      <header
        className="p-8 text-center"
        style={{ backgroundColor: colors.secondary }}
      >
        <h1
          className="text-4xl mb-2"
          style={{ fontFamily: fonts.heading, color: colors.primary }}
        >
          {site.partner1_name} & {site.partner2_name}
        </h1>
        <p style={{ color: colors.accent }}>
          {new Date(site.wedding_date).toLocaleDateString('fr-FR', {
            day: 'numeric',
            month: 'long',
            year: 'numeric'
          })}
        </p>
      </header>

      {/* Story Section */}
      <section className="p-8">
        <h2
          className="text-2xl mb-4"
          style={{ fontFamily: fonts.heading, color: colors.primary }}
        >
          Notre Histoire
          {aiTyping === 'story' && (
            <span className="ml-2 text-sm animate-pulse" style={{ color: colors.accent }}>
              ✨ Writing...
            </span>
          )}
        </h2>
        <p className="whitespace-pre-wrap">
          {getFieldContent('story') || 'Your love story will appear here...'}
          {aiTyping === 'story' && <span className="animate-pulse">|</span>}
        </p>
      </section>

      {/* Message Section */}
      <section
        className="p-8"
        style={{ backgroundColor: colors.secondary }}
      >
        <h2
          className="text-2xl mb-4"
          style={{ fontFamily: fonts.heading, color: colors.primary }}
        >
          Bienvenue
          {aiTyping === 'message' && (
            <span className="ml-2 text-sm animate-pulse" style={{ color: colors.accent }}>
              ✨ Writing...
            </span>
          )}
        </h2>
        <p className="whitespace-pre-wrap">
          {getFieldContent('message') || 'Your welcome message will appear here...'}
          {aiTyping === 'message' && <span className="animate-pulse">|</span>}
        </p>
      </section>
    </div>
  );
}
```

### Full Editor Layout Example

```tsx
// pages/SiteEditor.tsx
import React from 'react';
import { AiChat } from '../components/AiChat';
import { LivePreview } from '../components/LivePreview';

interface SiteEditorProps {
  siteId: number;
  token: string;
}

export function SiteEditor({ siteId, token }: SiteEditorProps) {
  return (
    <div className="h-screen flex">
      {/* Left Panel - Editor/Chat */}
      <div className="w-1/2 border-r flex flex-col">
        <div className="p-4 border-b bg-gray-50">
          <h2 className="font-semibold">AI Assistant</h2>
          <p className="text-sm text-gray-500">
            Chat with AI to customize your wedding site
          </p>
        </div>
        <div className="flex-1">
          <AiChat siteId={siteId} token={token} />
        </div>
      </div>

      {/* Right Panel - Live Preview */}
      <div className="w-1/2 flex flex-col">
        <div className="p-4 border-b bg-gray-50">
          <h2 className="font-semibold">Live Preview</h2>
          <p className="text-sm text-gray-500">
            Changes appear in real-time
          </p>
        </div>
        <div className="flex-1 bg-white">
          <LivePreview siteId={siteId} token={token} />
        </div>
      </div>
    </div>
  );
}
```

---

## Vue.js Integration Example

### Composable

```typescript
// composables/useLivePreview.ts
import { ref, onMounted, onUnmounted } from 'vue';
import { createConsumer } from '@rails/actioncable';

export function useLivePreview(siteId: number, token: string) {
  const site = ref(null);
  const aiTyping = ref<string | null>(null);
  const streamingContent = ref<Record<string, string>>({});
  const isConnected = ref(false);

  let subscription: any = null;

  onMounted(() => {
    const cable = createConsumer(`ws://localhost:3000/cable?token=${token}`);

    subscription = cable.subscriptions.create(
      { channel: "LivePreviewChannel", site_id: siteId },
      {
        connected() {
          isConnected.value = true;
        },
        disconnected() {
          isConnected.value = false;
        },
        received(data: any) {
          switch (data.type) {
            case 'site_state':
              site.value = data.site;
              break;
            case 'ai_typing':
              aiTyping.value = data.field;
              streamingContent.value[data.field] = '';
              break;
            case 'ai_chunk':
              streamingContent.value[data.field] =
                (streamingContent.value[data.field] || '') + data.content;
              break;
            case 'field_complete':
              site.value = { ...site.value, [data.field]: data.value };
              delete streamingContent.value[data.field];
              break;
            case 'ai_complete':
              aiTyping.value = null;
              break;
          }
        }
      }
    );
  });

  onUnmounted(() => {
    subscription?.unsubscribe();
  });

  const sendPrompt = (message: string, field?: string) => {
    subscription?.perform('prompt', { message, field });
  };

  const updateField = (field: string, value: string) => {
    subscription?.perform('update_field', { field, value });
  };

  return { site, aiTyping, streamingContent, isConnected, sendPrompt, updateField };
}
```

---

## API Client Service

```typescript
// services/api.ts
const API_URL = 'http://localhost:3000/api/v1';

interface ApiOptions {
  token: string;
}

export function createApiClient({ token }: ApiOptions) {
  const headers = {
    'Content-Type': 'application/json',
    'Authorization': `Bearer ${token}`
  };

  return {
    // AI endpoints
    ai: {
      generate(siteId: number, type: string, context = {}) {
        return fetch(`${API_URL}/sites/${siteId}/ai/generate`, {
          method: 'POST',
          headers,
          body: JSON.stringify({ type, context })
        }).then(r => r.json());
      },

      generateSync(siteId: number, type: string, context = {}) {
        return fetch(`${API_URL}/sites/${siteId}/ai/generate-sync`, {
          method: 'POST',
          headers,
          body: JSON.stringify({ type, context })
        }).then(r => r.json());
      },

      chat(siteId: number, message: string, targetField?: string) {
        return fetch(`${API_URL}/sites/${siteId}/ai/chat`, {
          method: 'POST',
          headers,
          body: JSON.stringify({ message, target_field: targetField })
        }).then(r => r.json());
      },

      refine(siteId: number, field: string, currentContent: string, instructions: string) {
        return fetch(`${API_URL}/sites/${siteId}/ai/refine`, {
          method: 'POST',
          headers,
          body: JSON.stringify({ field, current_content: currentContent, instructions })
        }).then(r => r.json());
      },

      suggest(siteId: number, field: string, context = {}) {
        return fetch(`${API_URL}/sites/${siteId}/ai/suggest`, {
          method: 'POST',
          headers,
          body: JSON.stringify({ field, ...context })
        }).then(r => r.json());
      },

      getConversations(siteId: number) {
        return fetch(`${API_URL}/sites/${siteId}/ai/conversations`, {
          headers
        }).then(r => r.json());
      }
    },

    // Sites endpoints
    sites: {
      get(id: number) {
        return fetch(`${API_URL}/sites/${id}`, { headers }).then(r => r.json());
      },

      update(id: number, data: Record<string, any>) {
        return fetch(`${API_URL}/sites/${id}`, {
          method: 'PUT',
          headers,
          body: JSON.stringify({ site: data })
        }).then(r => r.json());
      },

      getWizard(id: number) {
        return fetch(`${API_URL}/sites/${id}/wizard`, { headers }).then(r => r.json());
      }
    }
  };
}
```

---

## Generation Types Reference

| Type | Fields Updated | Streaming | Returns |
|------|----------------|-----------|---------|
| `story` | `story` | Yes | String (love story text) |
| `message` | `message` | Yes | String (welcome message) |
| `design` | `custom_colors`, `custom_fonts` | No | Object with colors/fonts |
| `faqs` | Creates FAQ records | No | Array of {question, answer} |

---

## Error Handling

All WebSocket messages with errors:
```json
{
  "type": "error" | "ai_error",
  "message": "Error description"
}
```

HTTP error responses:
```json
{
  "error": "Error description"
}
```

Common HTTP status codes:
- `202 Accepted` - Generation started (listen to WebSocket)
- `200 OK` - Sync generation complete
- `401 Unauthorized` - Invalid/missing token
- `403 Forbidden` - Not authorized for this site
- `404 Not Found` - Site not found
- `422 Unprocessable Entity` - Validation error
- `503 Service Unavailable` - AI provider error

---

## Best Practices

1. **Always listen to WebSocket before triggering generation**
2. **Show loading states** during AI typing
3. **Buffer streaming content** to avoid flicker
4. **Handle disconnections gracefully** with reconnection logic
5. **Debounce manual field updates** to avoid excessive broadcasts
6. **Cache conversation history** locally for faster loads
7. **Use optimistic updates** for better UX
