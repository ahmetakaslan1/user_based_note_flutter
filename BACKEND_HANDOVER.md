# 🤖 AI Context: User-Based Notes API Backend

**Purpose:** This file contains the technical specification of the completed Backend API. Use this context when building the Frontend (React/Next.js) or Mobile (React Native/Flutter) applications to understand the data flow and constraints.

## 🌐 API Configuration

- **Base URL:** `http://localhost:3000/api`
- **Swagger Documentation:** `http://localhost:3000/doc`
- **Authentication:** JWT (JSON Web Token) via Bearer Header.
  - Header Format: `Authorization: Bearer <your_access_token>`

## 🔐 Authentication Flow

1.  **Register:** `POST /auth/register`
    - Body: `{ "email": "user@example.com", "password": "password123", "firstName": "John", "lastName": "Doe" }`
2.  **Login:** `POST /auth/login`
    - Body: `{ "email": "user@example.com", "password": "password123" }`
    - Response: `{ "accessToken": "eyJhbGciOiJIUz..." }`
    - **Action**: Store `accessToken` securely (LocalStorage/SecureStore) and send it in the header for ALL other requests.

## 📦 Modules & Endpoints

### 1. Notes (`/notes`)

- **GET /notes**: List user's notes.
- **POST /notes**: Create note.
  - Body: `{ "title": "My Note", "content": "Details...", "categoryId": 1, "tagIds": [1, 2] }`
  - **Logic**: Validates that `categoryId` and `tagIds` exist and belong to the current user.
- **GET /notes/:id**: Get details.
- **PATCH /notes/:id**: Update.
- **DELETE /notes/:id**: Soft delete.

### 2. Categories (`/categories`)

- **Constraint**: `name` must be **UNIQUE** for the specific user.
- **GET /categories**: List user's categories.
- **POST /categories**: Create.
  - Body: `{ "name": "Work", "color": "#FF0000" }`
- **PATCH /categories/:id**: Update.
- **DELETE /categories/:id**: Soft delete.

### 3. Tags (`/tags`)

- **Constraint**: `name` must be **UNIQUE** for the specific user.
- **GET /tags**: List user's tags.
- **POST /tags**: Create.
  - Body: `{ "name": "Urgent" }`
- **PATCH /tags/:id**: Update.
- **DELETE /tags/:id**: Soft delete.

## 💾 Data Models (Frontend Interfaces)

Use these TypeScript interfaces as a reference for your Frontend Models:

```typescript
// User
interface User {
  id: number;
  email: string;
  firstName: string;
  lastName: string;
}

// Category
interface Category {
  id: number;
  name: string;
  color?: string; // Optional
  createdAt: string;
}

// Tag
interface Tag {
  id: number;
  name: string;
  createdAt: string;
}

// Note
interface Note {
  id: number;
  title: string;
  content: string;
  category?: Category; // Can be null
  tags: Tag[]; // Array of tags
  createdAt: string;
  updatedAt: string;
}
```

## 🛠️ Key Rules for AI Developer

1.  **Error Handling**: The API returns standard HTTP codes.
    - `401 Unauthorized`: Token missing or invalid.
    - `409 Conflict`: Trying to create a duplicate unique item (e.g., same Category name).
    - `404 Not Found`: Item not found or belongs to another user.
2.  **CORS**: Enabled for all origins.
3.  **Validation**: All inputs are validated strictly. Send exactly the types defined in DTOs.
