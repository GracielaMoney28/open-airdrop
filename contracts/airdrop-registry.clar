;; Airdrop Registry Contract
;; On-chain registry maintaining records for airdrop and proofs

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-claimed (err u102))
(define-constant err-invalid-proof (err u103))
(define-constant err-campaign-inactive (err u104))
(define-constant err-campaign-ended (err u105))
(define-constant err-invalid-amount (err u106))
(define-constant err-insufficient-balance (err u107))
(define-constant err-already-exists (err u108))

;; Data Variables
(define-data-var campaign-count uint u0)
(define-data-var total-claimed uint u0)
(define-data-var total-distributed uint u0)

;; Data Maps
(define-map campaigns
  uint
  {
    name: (string-ascii 50),
    creator: principal,
    merkle-root: (buff 32),
    total-allocation: uint,
    claimed-amount: uint,
    claim-count: uint,
    start-block: uint,
    end-block: uint,
    active: bool,
    created-at: uint
  }
)

(define-map claims
  { campaign-id: uint, claimer: principal }
  {
    amount: uint,
    claimed-at: uint,
    proof-hash: (buff 32)
  }
)

(define-map campaign-claims
  { campaign-id: uint, claimer: principal }
  bool
)

(define-map user-total-claims
  principal
  {
    total-campaigns: uint,
    total-amount: uint
  }
)

;; Private Functions
(define-private (is-campaign-active (campaign-id uint))
  (match (map-get? campaigns campaign-id)
    campaign
      (and
        (get active campaign)
        (>= stacks-block-height (get start-block campaign))
        (<= stacks-block-height (get end-block campaign))
      )
    false
  )
)

(define-private (has-claimed (campaign-id uint) (claimer principal))
  (default-to false (map-get? campaign-claims { campaign-id: campaign-id, claimer: claimer }))
)

(define-private (verify-merkle-proof (leaf (buff 32)) (proof (list 10 (buff 32))) (root (buff 32)))
  ;; Simplified merkle proof verification
  ;; In production, implement full merkle tree verification
  (is-eq leaf root)
)

;; Read-only Functions
(define-read-only (get-campaign (campaign-id uint))
  (ok (map-get? campaigns campaign-id))
)

(define-read-only (get-claim (campaign-id uint) (claimer principal))
  (ok (map-get? claims { campaign-id: campaign-id, claimer: claimer }))
)

(define-read-only (get-campaign-count)
  (ok (var-get campaign-count))
)

(define-read-only (get-total-claimed)
  (ok (var-get total-claimed))
)

(define-read-only (get-total-distributed)
  (ok (var-get total-distributed))
)

(define-read-only (check-claim-status (campaign-id uint) (claimer principal))
  (ok (has-claimed campaign-id claimer))
)

(define-read-only (get-user-claims (user principal))
  (ok (map-get? user-total-claims user))
)

(define-read-only (is-active (campaign-id uint))
  (ok (is-campaign-active campaign-id))
)

;; Public Functions - Admin

;; Create a new airdrop campaign
(define-public (create-campaign 
    (name (string-ascii 50))
    (merkle-root (buff 32))
    (total-allocation uint)
    (duration uint)
  )
  (let
    (
      (campaign-id (+ (var-get campaign-count) u1))
      (start-block stacks-block-height)
      (end-block (+ stacks-block-height duration))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> total-allocation u0) err-invalid-amount)
    (asserts! (> duration u0) err-invalid-amount)
    
    ;; Transfer allocation to contract
    (try! (stx-transfer? total-allocation tx-sender (as-contract tx-sender)))
    
    (map-set campaigns campaign-id
      {
        name: name,
        creator: tx-sender,
        merkle-root: merkle-root,
        total-allocation: total-allocation,
        claimed-amount: u0,
        claim-count: u0,
        start-block: start-block,
        end-block: end-block,
        active: true,
        created-at: stacks-block-height
      }
    )
    (var-set campaign-count campaign-id)
    (ok campaign-id)
  )
)

;; Update campaign merkle root
(define-public (update-merkle-root (campaign-id uint) (new-root (buff 32)))
  (let
    (
      (campaign (unwrap! (map-get? campaigns campaign-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get active campaign) err-campaign-inactive)
    
    (map-set campaigns campaign-id
      (merge campaign { merkle-root: new-root })
    )
    (ok true)
  )
)

;; Toggle campaign status
(define-public (toggle-campaign-status (campaign-id uint))
  (let
    (
      (campaign (unwrap! (map-get? campaigns campaign-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set campaigns campaign-id
      (merge campaign { active: (not (get active campaign)) })
    )
    (ok true)
  )
)

;; Extend campaign duration
(define-public (extend-campaign (campaign-id uint) (additional-blocks uint))
  (let
    (
      (campaign (unwrap! (map-get? campaigns campaign-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> additional-blocks u0) err-invalid-amount)
    
    (map-set campaigns campaign-id
      (merge campaign { end-block: (+ (get end-block campaign) additional-blocks) })
    )
    (ok true)
  )
)

;; Withdraw unclaimed funds after campaign ends
(define-public (withdraw-unclaimed (campaign-id uint))
  (let
    (
      (campaign (unwrap! (map-get? campaigns campaign-id) err-not-found))
      (unclaimed (- (get total-allocation campaign) (get claimed-amount campaign)))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> stacks-block-height (get end-block campaign)) err-campaign-inactive)
    (asserts! (> unclaimed u0) err-invalid-amount)
    
    ;; Transfer unclaimed funds back to owner
    (try! (as-contract (stx-transfer? unclaimed tx-sender contract-owner)))
    
    ;; Update campaign
    (map-set campaigns campaign-id
      (merge campaign { active: false })
    )
    (ok unclaimed)
  )
)

;; Public Functions - User Claims

;; Claim airdrop with merkle proof
(define-public (claim-airdrop 
    (campaign-id uint)
    (amount uint)
    (proof (list 10 (buff 32)))
    (leaf (buff 32))
  )
  (let
    (
      (campaign (unwrap! (map-get? campaigns campaign-id) err-not-found))
      (remaining (- (get total-allocation campaign) (get claimed-amount campaign)))
    )
    (asserts! (is-campaign-active campaign-id) err-campaign-inactive)
    (asserts! (not (has-claimed campaign-id tx-sender)) err-already-claimed)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= remaining amount) err-insufficient-balance)
    
    ;; Verify merkle proof
    (asserts! (verify-merkle-proof leaf proof (get merkle-root campaign)) err-invalid-proof)
    
    ;; Transfer tokens to claimer
    (try! (as-contract (stx-transfer? amount tx-sender tx-sender)))
    
    ;; Record claim
    (map-set claims
      { campaign-id: campaign-id, claimer: tx-sender }
      {
        amount: amount,
        claimed-at: stacks-block-height,
        proof-hash: leaf
      }
    )
    
    ;; Mark as claimed
    (map-set campaign-claims { campaign-id: campaign-id, claimer: tx-sender } true)
    
    ;; Update campaign stats
    (map-set campaigns campaign-id
      (merge campaign
        {
          claimed-amount: (+ (get claimed-amount campaign) amount),
          claim-count: (+ (get claim-count campaign) u1)
        }
      )
    )
    
    ;; Update user total claims
    (match (map-get? user-total-claims tx-sender)
      user-claims
        (map-set user-total-claims tx-sender
          {
            total-campaigns: (+ (get total-campaigns user-claims) u1),
            total-amount: (+ (get total-amount user-claims) amount)
          }
        )
      ;; First claim for user
      (map-set user-total-claims tx-sender
        {
          total-campaigns: u1,
          total-amount: amount
        }
      )
    )
    
    ;; Update global stats
    (var-set total-claimed (+ (var-get total-claimed) u1))
    (var-set total-distributed (+ (var-get total-distributed) amount))
    
    (ok amount)
  )
)

;; Batch claim for multiple campaigns
(define-public (batch-claim 
    (claims-data (list 5 { campaign-id: uint, amount: uint, proof: (list 10 (buff 32)), leaf: (buff 32) }))
  )
  (let
    (
      (results (map process-single-claim claims-data))
    )
    (ok results)
  )
)

;; Private helper for batch claims
(define-private (process-single-claim (claim-data { campaign-id: uint, amount: uint, proof: (list 10 (buff 32)), leaf: (buff 32) }))
  (match (claim-airdrop 
      (get campaign-id claim-data)
      (get amount claim-data)
      (get proof claim-data)
      (get leaf claim-data)
    )
    success success
    error error
  )
)

;; title: airdrop-registry
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

