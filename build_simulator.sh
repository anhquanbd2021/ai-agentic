#!/bin/bash
# ====================================================================
# OpenWebUI Simulator - ULTIMATE BUILD SCRIPT (Enhanced for Local LLMs)
# Phase Dependency Graph + Parallel Execution + State + Self-Healing
# ====================================================================

set -uo pipefail

# Fallback default for AIDER_CMD_BASE if not exported in your environment
AIDER_CMD_BASE="${AIDER_CMD_BASE:-aider --architect}"

# State persistence file
STATE_FILE=".build_state"
touch "$STATE_FILE"

# ====================== DEPENDENCY GRAPH ======================
declare -A DEPENDENCIES
DEPENDENCIES=(
  ["Phase 1: Layout"]="none"
  ["Phase 2: Authentication"]="Phase 1: Layout"
  ["Phase 3: Conversations"]="Phase 2: Authentication"
  ["Phase 4: Model Selector"]="Phase 1: Layout"
  ["Phase 5: Streaming Chat"]="Phase 3: Conversations Phase 4: Model Selector"
  ["Phase 6: Vision Support"]="Phase 5: Streaming Chat"
  ["Phase 7: RAG / Knowledge"]="Phase 5: Streaming Chat"
  ["Phase 8: Settings & Theme"]="Phase 1: Layout"
  ["Phase 9: Admin Dashboard"]="Phase 2: Authentication Phase 3: Conversations"
  ["Phase 10: Polish & UX"]="Phase 5: Streaming Chat Phase 8: Settings & Theme"
  ["Phase 11: Playwright E2E"]="Phase 10: Polish & UX"
)

MAX_CONCURRENT=2
MAX_RETRIES=3

# Colors + Progress
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; NC='\033[0m'

log() { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[✓]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Check if a phase was already completed in a previous run
is_phase_completed() {
  local phase="$1"
  grep -Fxq "$phase" "$STATE_FILE" 2>/dev/null
}

# The feedback-driven, self-healing runner
run_phase() {
  local phase="$1"
  
  if is_phase_completed "$phase"; then
    success "Skipping (Already completed): $phase"
    return 0
  fi

  log "Executing: $phase"
  $AIDER_CMD_BASE --message "$phase"
  
  for attempt in $(seq 1 $MAX_RETRIES); do
    log "Verifying build for $phase (Attempt $attempt/$MAX_RETRIES)..."
    
    # Run lint and build, capturing output for error feedback loops
    if npm run lint -- --fix > /dev/null 2>&1 && npm run build > build_error.log 2>&1; then
      success "$phase completed successfully!"
      echo "$phase" >> "$STATE_FILE"
      rm -f build_error.log
      return 0
    fi
    
    warn "Build failed on $phase. Feeding logs to AI for self-healing..."
    
    # Extract compiler context (lines containing error info, tailing the last 25 lines)
    local error_context
    error_context=$(tail -n 25 build_error.log | sed 's/"/\\"/g')
    
    # Instruct Aider using exact log details
    $AIDER_CMD_BASE --message "The build failed during $phase execution. Fix the compiler/lint errors listed here carefully:\n\n$error_context"
  done

  error "Fatal: $phase failed to compile after $MAX_RETRIES corrections."
  return 1
}

# ====================== MAIN EXECUTION ======================
log "Starting build with Dependency Graph..."
log "State management active. Checkpoints saved to: $STATE_FILE"

completed=()
# Load initial completed array from state file for proper loop counting
while IFS= read -r line; do
  [[ -n "$line" ]] && completed+=("$line")
done < "$STATE_FILE"

while [ ${#completed[@]} -lt ${#DEPENDENCIES[@]} ]; do
  ready=()
  
  for phase in "${!DEPENDENCIES[@]}"; do
    if is_phase_completed "$phase"; then
      # Synced dynamic protection
      [[ " ${completed[*]} " == *" $phase "* ]] || completed+=("$phase")
      continue
    fi
    
    deps=${DEPENDENCIES[$phase]}
    can_run=true
    
    if [ "$deps" != "none" ]; then
      for dep in $deps; do
        if ! is_phase_completed "$dep"; then
          can_run=false
          break
        fi
      done
    fi
    
    $can_run && ready+=("$phase")
  done

  # Break early if nothing is left to process but count matches
  [ ${#ready[@]} -eq 0 ] && break

  # Process available items concurrently up to MAX_CONCURRENT
  launched=0
  for ((i=0; i<${#ready[@]} && launched<MAX_CONCURRENT; i++)); do
    run_phase "${ready[$i]}" &
    pid_pool[$launched]=$!
    phase_pool[$launched]="${ready[$i]}"
    ((launched++))
  done

  # Evaluate asynchronous task returns
  for ((i=0; i<launched; i++)); do
    wait "${pid_pool[$i]}" || { 
      error "Pipeline halted due to critical structural failure in: ${phase_pool[$i]}"; 
      exit 1; 
    }
    if ! is_phase_completed "${phase_pool[$i]}"; then
       echo "${phase_pool[$i]}" >> "$STATE_FILE"
    fi
  done

  # Re-evaluate array states safely
  completed=()
  while IFS= read -r line; do
    [[ -n "$line" ]] && completed+=("$line")
  done < "$STATE_FILE"
done

success "All compilation phases successfully handled!"