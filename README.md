

# 🗳️ StacksVote: Decentralized Governance Protocol

**StacksVote** is a **decentralized, secure, and transparent governance protocol** built on the Stacks blockchain. It enables token holders or participants to propose, discuss, and vote on protocol-level changes through a **multi-proposal voting system** with **time-locked execution** phases.

---

## ⚙️ Overview

StacksVote allows anyone (or a designated set of actors) to:

* **Create proposals** with a title, description, and quorum threshold.
* **Vote** for or against proposals during an open voting period.
* **Finalize** proposals automatically determining whether they pass or fail.
* **Delay execution** of successful proposals for a time-lock period, allowing for safety checks and governance transparency.

The system enforces **strict validation**, **double-vote prevention**, and **state transitions** for reliable governance workflows.

---

## 🧩 Core Features

| Feature                   | Description                                                                            |
| ------------------------- | -------------------------------------------------------------------------------------- |
| **Proposal Creation**     | Any user can create a proposal with a title, description, and quorum threshold.        |
| **Voting System**         | Each proposal is open for voting during a defined `VOTING_PERIOD` (~1 week in blocks). |
| **Quorum Thresholds**     | Customizable per proposal (0–100%), determining minimum participation.                 |
| **Time-Locked Execution** | Passed proposals enter a delayed execution phase (`EXECUTION_DELAY`, ~24 hours).       |
| **Immutable Records**     | All votes, proposals, and states are permanently stored on-chain.                      |
| **Error Handling**        | Standardized and descriptive error codes for debugging and auditing.                   |

---

## 🔐 Error Definitions

| Error                          | Code    | Meaning                                          |
| ------------------------------ | ------- | ------------------------------------------------ |
| `ERR_INVALID_INPUT`            | `u1000` | Invalid input (title, description, quorum, etc.) |
| `ERR_PROPOSAL_NOT_FOUND`       | `u1001` | Proposal does not exist                          |
| `ERR_INSUFFICIENT_PERMISSIONS` | `u1002` | Caller lacks permission for the action           |
| `ERR_VOTING_CLOSED`            | `u1003` | Voting is not active or has ended                |
| `ERR_ALREADY_VOTED`            | `u1004` | Voter has already cast a vote                    |
| `ERR_EXECUTION_FAILED`         | `u1005` | Proposal execution failed                        |
| `ERR_INVALID_STATE`            | `u1006` | Invalid proposal state transition                |

---

## 🕒 Constants

| Constant          | Value       | Description                                      |
| ----------------- | ----------- | ------------------------------------------------ |
| `VOTING_PERIOD`   | `u1008`     | Duration of the voting phase (~1 week in blocks) |
| `EXECUTION_DELAY` | `u144`      | Delay before execution (~24 hours)               |
| `CONTRACT_OWNER`  | `tx-sender` | Contract deployer or governance admin            |

---

## 🗂️ Data Structures

### Proposal Map

| Field              | Type               | Description                                                        |
| ------------------ | ------------------ | ------------------------------------------------------------------ |
| `creator`          | `principal`        | Address of proposal creator                                        |
| `title`            | `string-ascii 128` | Proposal title                                                     |
| `description`      | `string-ascii 512` | Proposal description                                               |
| `voting-start`     | `uint`             | Block height voting begins                                         |
| `voting-end`       | `uint`             | Block height voting ends                                           |
| `votes-for`        | `uint`             | Count of “for” votes                                               |
| `votes-against`    | `uint`             | Count of “against” votes                                           |
| `quorum-threshold` | `uint`             | Minimum % participation required                                   |
| `status`           | `string-ascii 20`  | Proposal state: `"active"`, `"passed"`, `"rejected"`, `"executed"` |
| `execution-block`  | `uint`             | Block height when execution can occur                              |

---

## 🧭 Contract Functions

### 📤 Public Functions

#### `create-proposal (title, description, quorum-threshold)`

Creates a new governance proposal.
**Returns:** `(ok proposal-id)`
**Fails with:** `ERR_INVALID_INPUT`

#### `cast-vote (proposal-id, support)`

Casts a vote on an active proposal.

* `support = true` → Vote **For**
* `support = false` → Vote **Against**
  **Returns:** `(ok true)`
  **Fails with:** `ERR_PROPOSAL_NOT_FOUND`, `ERR_ALREADY_VOTED`, `ERR_VOTING_CLOSED`

#### `finalize-proposal (proposal-id)`

Finalizes voting once the voting period ends.
Automatically sets the proposal status to `"passed"` or `"rejected"`.
**Returns:** `(ok "passed" | "rejected")`
**Fails with:** `ERR_INVALID_STATE`, `ERR_VOTING_CLOSED`

---

### 📖 Read-Only Functions

#### `get-proposal (proposal-id)`

Returns full proposal details.

#### `get-voter-status (proposal-id, voter)`

Returns whether the voter has voted and their vote direction.

#### `get-total-proposals`

Returns the total number of proposals created.

---

## 🔄 Proposal Lifecycle

1. **Create Proposal** → Active
2. **Voting Period (1 week)** → Users cast votes
3. **Voting Ends** → Proposal finalized as “passed” or “rejected”
4. **Passed Proposal** → Time-locked execution period (~24h)
5. **Execution Phase** → External logic (e.g., DAO treasury action)

---

## 🧪 Example Usage

```clarity
;; Create proposal
(contract-call? .stacks-vote create-proposal "Upgrade Protocol" "Proposal to update fee structure" u60)

;; Cast vote in favor
(contract-call? .stacks-vote cast-vote u1 true)

;; Finalize after voting ends
(contract-call? .stacks-vote finalize-proposal u1)
```

---

## 🛡️ Security & Design

* **Immutable governance logic**: State transitions are enforced by contract conditions.
* **Double-vote protection**: Each address can vote only once per proposal.
* **State validation**: Prevents invalid transitions (e.g., re-finalizing proposals).
* **Time-lock safety**: Provides buffer before proposal execution.

---

## 📘 License

This project is released under the **MIT License**.
Use freely with attribution.

---

Would you like me to include a **“Deployment & Testing”** section (e.g., using Clarinet commands and test cases) to make it a complete developer README?
