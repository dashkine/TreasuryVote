
;; title: TreasuryVote
;; version: 1.0.0
;; summary: A DAO treasury allocation voting system
;; description: Smart contract for managing treasury fund allocations through democratic voting

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u101))
(define-constant ERR_PROPOSAL_EXPIRED (err u102))
(define-constant ERR_PROPOSAL_NOT_ACTIVE (err u103))
(define-constant ERR_ALREADY_VOTED (err u104))
(define-constant ERR_INSUFFICIENT_FUNDS (err u105))
(define-constant ERR_PROPOSAL_NOT_PASSED (err u106))
(define-constant ERR_PROPOSAL_ALREADY_EXECUTED (err u107))
(define-constant ERR_INVALID_AMOUNT (err u108))

(define-constant VOTING_PERIOD u1440) ;; 1440 blocks (~1 day)
(define-constant QUORUM_THRESHOLD u50) ;; 50% of total voters needed
(define-constant APPROVAL_THRESHOLD u60) ;; 60% approval needed to pass

;; data vars
(define-data-var proposal-counter uint u0)
(define-data-var total-voters uint u0)
(define-data-var treasury-balance uint u0)

;; data maps
(define-map proposals 
  { proposal-id: uint }
  {
    proposer: principal,
    recipient: principal,
    amount: uint,
    title: (string-ascii 100),
    description: (string-ascii 500),
    start-block: uint,
    end-block: uint,
    votes-for: uint,
    votes-against: uint,
    executed: bool
  }
)

(define-map votes
  { proposal-id: uint, voter: principal }
  { vote: bool } ;; true = for, false = against
)

(define-map voters
  { voter: principal }
  { registered: bool, voting-power: uint }
)

;; public functions

;; Register as a voter (for simplicity, equal voting power for all)
(define-public (register-voter)
  (let ((caller tx-sender))
    (if (is-none (map-get? voters { voter: caller }))
      (begin
        (map-set voters { voter: caller } { registered: true, voting-power: u1 })
        (var-set total-voters (+ (var-get total-voters) u1))
        (ok true)
      )
      (ok false) ;; Already registered
    )
  )
)

;; Create a new treasury allocation proposal
(define-public (create-proposal (recipient principal) (amount uint) (title (string-ascii 100)) (description (string-ascii 500)))
  (let 
    (
      (proposal-id (+ (var-get proposal-counter) u1))
      (start-block block-height)
      (end-block (+ block-height VOTING_PERIOD))
      (caller tx-sender)
    )
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (<= amount (var-get treasury-balance)) ERR_INSUFFICIENT_FUNDS)
    (asserts! (default-to false (get registered (map-get? voters { voter: caller }))) ERR_UNAUTHORIZED)
    
    (map-set proposals
      { proposal-id: proposal-id }
      {
        proposer: caller,
        recipient: recipient,
        amount: amount,
        title: title,
        description: description,
        start-block: start-block,
        end-block: end-block,
        votes-for: u0,
        votes-against: u0,
        executed: false
      }
    )
    (var-set proposal-counter proposal-id)
    (ok proposal-id)
  )
)

;; Vote on a proposal
(define-public (vote (proposal-id uint) (vote-for bool))
  (let 
    (
      (caller tx-sender)
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND))
      (voter-data (unwrap! (map-get? voters { voter: caller }) ERR_UNAUTHORIZED))
      (voting-power (get voting-power voter-data))
    )
    (asserts! (get registered voter-data) ERR_UNAUTHORIZED)
    (asserts! (<= block-height (get end-block proposal)) ERR_PROPOSAL_EXPIRED)
    (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: caller })) ERR_ALREADY_VOTED)
    
    ;; Record the vote
    (map-set votes { proposal-id: proposal-id, voter: caller } { vote: vote-for })
    
    ;; Update proposal vote counts
    (if vote-for
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-for: (+ (get votes-for proposal) voting-power) })
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-against: (+ (get votes-against proposal) voting-power) })
      )
    )
    (ok true)
  )
)

;; Execute a passed proposal
(define-public (execute-proposal (proposal-id uint))
  (let 
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND))
      (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
      (required-quorum (/ (* (var-get total-voters) QUORUM_THRESHOLD) u100))
      (approval-rate (if (> total-votes u0) (/ (* (get votes-for proposal) u100) total-votes) u0))
    )
    (asserts! (> block-height (get end-block proposal)) ERR_PROPOSAL_NOT_ACTIVE)
    (asserts! (not (get executed proposal)) ERR_PROPOSAL_ALREADY_EXECUTED)
    (asserts! (>= total-votes required-quorum) ERR_PROPOSAL_NOT_PASSED)
    (asserts! (>= approval-rate APPROVAL_THRESHOLD) ERR_PROPOSAL_NOT_PASSED)
    (asserts! (>= (var-get treasury-balance) (get amount proposal)) ERR_INSUFFICIENT_FUNDS)
    
    ;; Mark as executed
    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal { executed: true })
    )
    
    ;; Update treasury balance
    (var-set treasury-balance (- (var-get treasury-balance) (get amount proposal)))
    
    ;; Transfer funds (in a real implementation, this would transfer STX)
    ;; For now, we just update the balance
    (ok true)
  )
)

;; Admin function to deposit funds to treasury
(define-public (deposit-to-treasury (amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (var-set treasury-balance (+ (var-get treasury-balance) amount))
    (ok true)
  )
)

;; read only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

;; Get voter information
(define-read-only (get-voter (voter principal))
  (map-get? voters { voter: voter })
)

;; Get vote for a specific proposal and voter
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Get current proposal counter
(define-read-only (get-proposal-counter)
  (var-get proposal-counter)
)

;; Get total registered voters
(define-read-only (get-total-voters)
  (var-get total-voters)
)

;; Get current treasury balance
(define-read-only (get-treasury-balance)
  (var-get treasury-balance)
)

;; Check if proposal has passed
(define-read-only (has-proposal-passed (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal
    (let 
      (
        (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
        (required-quorum (/ (* (var-get total-voters) QUORUM_THRESHOLD) u100))
        (approval-rate (if (> total-votes u0) (/ (* (get votes-for proposal) u100) total-votes) u0))
      )
      (and 
        (> block-height (get end-block proposal))
        (>= total-votes required-quorum)
        (>= approval-rate APPROVAL_THRESHOLD)
      )
    )
    false
  )
)

;; private functions
;;

