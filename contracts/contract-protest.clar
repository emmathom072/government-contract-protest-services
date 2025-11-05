(define-map protests
  { protest-id: uint }
  {
    contract-number: (string-ascii 50),
    protester: principal,
    agency: (string-ascii 100),
    bid-amount: uint,
    filing-date: uint,
    status: (string-ascii 20)
  }
)

(define-map bid-reviews
  { protest-id: uint }
  {
    review-findings: (string-ascii 300),
    legal-grounds: (string-ascii 200),
    merit-score: uint,
    reviewed-by: principal,
    review-date: uint
  }
)

(define-map protest-preparations
  { protest-id: uint }
  {
    evidence-summary: (string-ascii 300),
    legal-arguments: (string-ascii 300),
    estimated-cost: uint,
    preparation-status: (string-ascii 20)
  }
)

(define-map hearing-representations
  { protest-id: uint, hearing-id: uint }
  {
    hearing-date: uint,
    representative: principal,
    arguments-presented: (string-ascii 300),
    outcome: (string-ascii 50),
    notes: (string-ascii 200)
  }
)

(define-map resolution-negotiations
  { protest-id: uint }
  {
    proposed-resolution: (string-ascii 300),
    negotiation-status: (string-ascii 20),
    settlement-amount: uint,
    final-outcome: (string-ascii 100)
  }
)

(define-data-var protest-counter uint u0)
(define-data-var hearing-counter uint u0)

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-value (err u103))

(define-public (file-protest
  (contract-number (string-ascii 50))
  (agency (string-ascii 100))
  (bid-amount uint))
  (let
    (
      (protest-id (+ (var-get protest-counter) u1))
    )
    (map-set protests
      { protest-id: protest-id }
      {
        contract-number: contract-number,
        protester: tx-sender,
        agency: agency,
        bid-amount: bid-amount,
        filing-date: stacks-block-height,
        status: "filed"
      }
    )
    (var-set protest-counter protest-id)
    (ok protest-id)
  )
)

(define-public (conduct-bid-review
  (protest-id uint)
  (review-findings (string-ascii 300))
  (legal-grounds (string-ascii 200))
  (merit-score uint))
  (let
    (
      (protest (unwrap! (map-get? protests { protest-id: protest-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get protester protest)) err-unauthorized)
    (asserts! (<= merit-score u100) err-invalid-value)
    (map-set bid-reviews
      { protest-id: protest-id }
      {
        review-findings: review-findings,
        legal-grounds: legal-grounds,
        merit-score: merit-score,
        reviewed-by: tx-sender,
        review-date: stacks-block-height
      }
    )
    (ok true)
  )
)

(define-public (prepare-protest
  (protest-id uint)
  (evidence-summary (string-ascii 300))
  (legal-arguments (string-ascii 300))
  (estimated-cost uint))
  (let
    (
      (protest (unwrap! (map-get? protests { protest-id: protest-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get protester protest)) err-unauthorized)
    (map-set protest-preparations
      { protest-id: protest-id }
      {
        evidence-summary: evidence-summary,
        legal-arguments: legal-arguments,
        estimated-cost: estimated-cost,
        preparation-status: "prepared"
      }
    )
    (map-set protests
      { protest-id: protest-id }
      (merge protest { status: "prepared" })
    )
    (ok true)
  )
)

(define-public (record-hearing
  (protest-id uint)
  (representative principal)
  (arguments-presented (string-ascii 300))
  (outcome (string-ascii 50))
  (notes (string-ascii 200)))
  (let
    (
      (protest (unwrap! (map-get? protests { protest-id: protest-id }) err-not-found))
      (hearing-id (+ (var-get hearing-counter) u1))
    )
    (asserts! (is-eq tx-sender (get protester protest)) err-unauthorized)
    (map-set hearing-representations
      { protest-id: protest-id, hearing-id: hearing-id }
      {
        hearing-date: stacks-block-height,
        representative: representative,
        arguments-presented: arguments-presented,
        outcome: outcome,
        notes: notes
      }
    )
    (var-set hearing-counter hearing-id)
    (map-set protests
      { protest-id: protest-id }
      (merge protest { status: "hearing" })
    )
    (ok hearing-id)
  )
)

(define-public (negotiate-resolution
  (protest-id uint)
  (proposed-resolution (string-ascii 300))
  (settlement-amount uint))
  (let
    (
      (protest (unwrap! (map-get? protests { protest-id: protest-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get protester protest)) err-unauthorized)
    (map-set resolution-negotiations
      { protest-id: protest-id }
      {
        proposed-resolution: proposed-resolution,
        negotiation-status: "negotiating",
        settlement-amount: settlement-amount,
        final-outcome: ""
      }
    )
    (map-set protests
      { protest-id: protest-id }
      (merge protest { status: "negotiating" })
    )
    (ok true)
  )
)

(define-public (finalize-resolution (protest-id uint) (final-outcome (string-ascii 100)))
  (let
    (
      (protest (unwrap! (map-get? protests { protest-id: protest-id }) err-not-found))
      (negotiation (unwrap! (map-get? resolution-negotiations { protest-id: protest-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get protester protest)) err-unauthorized)
    (map-set resolution-negotiations
      { protest-id: protest-id }
      (merge negotiation { negotiation-status: "resolved", final-outcome: final-outcome })
    )
    (map-set protests
      { protest-id: protest-id }
      (merge protest { status: "resolved" })
    )
    (ok true)
  )
)

(define-read-only (get-protest (protest-id uint))
  (map-get? protests { protest-id: protest-id })
)

(define-read-only (get-bid-review (protest-id uint))
  (map-get? bid-reviews { protest-id: protest-id })
)

(define-read-only (get-preparation (protest-id uint))
  (map-get? protest-preparations { protest-id: protest-id })
)

(define-read-only (get-hearing (protest-id uint) (hearing-id uint))
  (map-get? hearing-representations { protest-id: protest-id, hearing-id: hearing-id })
)

(define-read-only (get-negotiation (protest-id uint))
  (map-get? resolution-negotiations { protest-id: protest-id })
)

