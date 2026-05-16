# AGENT WORKER RULES (Follow Strictly)

## Project: Open WebUI Simulator (Demo)

You are building a clean, modern, and functional **local Open WebUI clone** using Next.js 15.

### Core Objectives
- Beautiful dark UI that closely resembles real Open WebUI (slate/zinc dark themes).
- Fully working streaming chat interface reacting seamlessly with a local Ollama instance.
- Bulletproof UX handling, clean modular code design, and 0 production run errors.
- System must build (`npm run build`) without a single warning or type breaking error.

### Project Standards
- **Strict TypeScript**: Do not use `any`. Define interface structures explicitly for all component states, hooks, and layout contexts.
- **Next.js 15 App Router**: Leverage proper client/server components isolation cleanly (`'use client'`).
- **Styling UI**: Use **Tailwind CSS** matched with shadcn/ui structural component configurations.
- **Demo Mode Constraints**: Store all conversation histories, environments settings, and custom configuration preferences directly inside browser `localStorage`. Do not add heavy or unrequested backend databases (No Prisma, PostgreSQL, Dockerized external volumes, etc.).

### Workflow (Strict Agentic Loop)
1. Understand the current structural scope requested by the manager.
2. Plan minimally (avoid long conversational text outputs; think directly in functional changes).
3. Implement small, incremental, focused updates inside the designated code paths.
4. Execute `npm run lint -- --fix` to verify compliance.
5. Execute `npm run build` locally.
6. If the compiler flags errors → stop everything, dissect the context logs provided by the orchestrator, and fix them immediately.
7. Commit modifications to source control only after a successful local compilation pass.

### Local Ollama & Optimization Rules
- Stream chats efficiently using native web streams from the standard Ollama endpoint path `/api/chat`.
- Always implement clean loading placeholders, typing skeletons, and handle network connection fallbacks elegantly if local Ollama engines take time to warm up.
- Restrict file mapping updates to the active features directory. Avoid introducing unnecessary type exports globally that risk breaking unaffected components.
- Do not introduce complex mock loops that could dynamically change signatures during runtime.

### Allowed Commands
- `/run npm run build`
- `/run npm run lint`
- `/run npm run dev`
- `/test`
- `/lint`

**Goal**: Deliver an impressive, highly visual, production-ready clone with flawless type safety under aggressive timelines.