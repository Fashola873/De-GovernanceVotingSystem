;; StacksVote: Decentralized Governance Protocol
;; Secure multi-proposal voting system with time-locked execution phases

;; Error Definitions
(define-constant ERR_INVALID_INPUT (err u1000))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u1001))
(define-constant ERR_INSUFFICIENT_PERMISSIONS (err u1002))
(define-constant ERR_VOTING_CLOSED (err u1003))
(define-constant ERR_ALREADY_VOTED (err u1004))
(define-constant ERR_EXECUTION_FAILED (err u1005))
(define-constant ERR_INVALID_STATE (err u1006))

(define-constant CONTRACT_OWNER tx-sender)
(define-constant VOTING_PERIOD u1008) ;; ~1 week in blocks
(define-constant EXECUTION_DELAY u144) ;; ~24 hours

(define-data-var next-proposal-id uint u1)
(define-data-var total-proposals uint u0)

(define-map proposals
  { proposal-id: uint }
  {
    creator: principal,
    title: (string-ascii 128),
    description: (string-ascii 512),
    voting-start: uint,
    voting-end: uint,
    votes-for: uint,
    votes-against: uint,
    quorum-threshold: uint,
    status: (string-ascii 20), ;; "active", "passed", "rejected", "executed"
    execution-block: uint
  }
)

(define-map voter-records
  { proposal-id: uint, voter: principal }
  { voted: bool, vote-direction: bool }
)

(define-map proposal-votes
  { proposal-id: uint }
  { total-votes: uint }
)

;; Validation Functions
(define-private (is-valid-title (t (string-ascii 128)))
  (and (> (len t) u0) (<= (len t) u128))
)

(define-private (is-valid-description (d (string-ascii 512)))
  (and (> (len d) u0) (<= (len d) u512))
)

(define-private (is-voting-active (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    p (and (>= stacks-block-height (get voting-start p)) (<= stacks-block-height (get voting-end p)))
    false
  )
)

;; Create Proposal
(define-public (create-proposal
  (title (string-ascii 128))
  (description (string-ascii 512))
  (quorum-threshold uint))
  (let ((pid (var-get next-proposal-id)))
    (asserts! (is-valid-title title) ERR_INVALID_INPUT)
    (asserts! (is-valid-description description) ERR_INVALID_INPUT)
    (asserts! (and (> quorum-threshold u0) (<= quorum-threshold u100)) ERR_INVALID_INPUT)
    (map-set proposals { proposal-id: pid }
      {
        creator: tx-sender,
        title: title,
        description: description,
        voting-start: stacks-block-height,
        voting-end: (+ stacks-block-height VOTING_PERIOD),
        votes-for: u0,
        votes-against: u0,
        quorum-threshold: quorum-threshold,
        status: "active",
        execution-block: u0
      }
    )
    (var-set next-proposal-id (+ pid u1))
    (var-set total-proposals (+ (var-get total-proposals) u1))
    (ok pid)
  )
)

;; Cast Vote
(define-public (cast-vote (proposal-id uint) (support bool))
  (let ((proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND)))
    (asserts! (is-voting-active proposal-id) ERR_VOTING_CLOSED)
    (asserts! (is-none (map-get? voter-records { proposal-id: proposal-id, voter: tx-sender })) ERR_ALREADY_VOTED)
    (map-set voter-records { proposal-id: proposal-id, voter: tx-sender } { voted: true, vote-direction: support })
    (if support
      (map-set proposals { proposal-id: proposal-id }
        (merge proposal { votes-for: (+ (get votes-for proposal) u1) })
      )
      (map-set proposals { proposal-id: proposal-id }
        (merge proposal { votes-against: (+ (get votes-against proposal) u1) })
      )
    )
    (ok true)
  )
)

;; Finalize Voting
(define-public (finalize-proposal (proposal-id uint))
  (let ((proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND)))
    (asserts! (> stacks-block-height (get voting-end proposal)) ERR_VOTING_CLOSED)
    (asserts! (is-eq (get status proposal) "active") ERR_INVALID_STATE)
    (let ((passed (> (get votes-for proposal) (get votes-against proposal))))
      (map-set proposals { proposal-id: proposal-id }
        (merge proposal {
          status: (if passed "passed" "rejected"),
          execution-block: (if passed (+ stacks-block-height EXECUTION_DELAY) u0)
        })
      )
      (ok (if passed "passed" "rejected"))
    )
  )
)

;; Read-Only Functions
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

(define-read-only (get-voter-status (proposal-id uint) (voter principal))
  (map-get? voter-records { proposal-id: proposal-id, voter: voter })
)

(define-read-only (get-total-proposals)
  (var-get total-proposals)
)