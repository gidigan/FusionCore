;; title: FusionCore
;; version: 1.0.0
;; summary: Fusion energy and breakthrough power generation technology primitives
;; description: A smart contract system for managing fusion reactors, energy credits,
;;              power generation tracking, and research contributions in the fusion energy ecosystem

;; traits
;;

;; token definitions
;; Define fungible token for Energy Credits (EGC)
(define-fungible-token energy-credit)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-reactor-inactive (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-unauthorized (err u106))

;; Reactor status constants
(define-constant status-active u1)
(define-constant status-inactive u2)
(define-constant status-maintenance u3)
(define-constant status-decommissioned u4)

;; data vars
;;
(define-data-var total-reactors uint u0)
(define-data-var total-energy-generated uint u0)
(define-data-var total-research-contributions uint u0)

;; data maps
;;

;; Map of fusion reactors with their metadata
(define-map reactors
  { reactor-id: uint }
  {
    owner: principal,
    name: (string-ascii 50),
    capacity: uint,  ;; in megawatts
    status: uint,
    total-generated: uint,
    activation-block: uint,
    last-maintenance: uint
  }
)

;; Map of power generation events
(define-map power-generation-events
  { event-id: uint }
  {
    reactor-id: uint,
    energy-amount: uint,  ;; in megawatt-hours
    timestamp: uint,
    operator: principal,
    efficiency-rating: uint  ;; percentage (0-100)
  }
)

;; Map of research contributions
(define-map research-contributions
  { contribution-id: uint }
  {
    contributor: principal,
    description: (string-utf8 256),
    energy-credits-awarded: uint,
    block-height: uint,
    verified: bool
  }
)

;; Track reactor ownership
(define-map reactor-ownership
  { owner: principal, reactor-id: uint }
  { owned: bool }
)

;; Track energy credit balances (redundant with token but useful for queries)
(define-map energy-credit-balances
  { holder: principal }
  { balance: uint }
)

;; Counter for generating unique IDs
(define-data-var next-event-id uint u0)
(define-data-var next-contribution-id uint u0)

;; public functions
;;

;; Register a new fusion reactor
(define-public (register-reactor (name (string-ascii 50)) (capacity uint))
  (let
    (
      (reactor-id (+ (var-get total-reactors) u1))
    )
    (asserts! (> capacity u0) err-invalid-amount)

    (map-set reactors
      { reactor-id: reactor-id }
      {
        owner: tx-sender,
        name: name,
        capacity: capacity,
        status: status-active,
        total-generated: u0,
        activation-block: stacks-block-height,
        last-maintenance: stacks-block-height
      }
    )

    (map-set reactor-ownership
      { owner: tx-sender, reactor-id: reactor-id }
      { owned: true }
    )

    (var-set total-reactors reactor-id)
    (ok reactor-id)
  )
)

;; Record a power generation event
(define-public (record-power-generation
    (reactor-id uint)
    (energy-amount uint)
    (efficiency-rating uint))
  (let
    (
      (reactor (unwrap! (map-get? reactors { reactor-id: reactor-id }) err-not-found))
      (event-id (+ (var-get next-event-id) u1))
    )
    ;; Verify reactor ownership
    (asserts! (is-eq (get owner reactor) tx-sender) err-unauthorized)
    ;; Verify reactor is active
    (asserts! (is-eq (get status reactor) status-active) err-reactor-inactive)
    ;; Verify valid inputs
    (asserts! (and (> energy-amount u0) (<= efficiency-rating u100)) err-invalid-amount)

    ;; Record the generation event
    (map-set power-generation-events
      { event-id: event-id }
      {
        reactor-id: reactor-id,
        energy-amount: energy-amount,
        timestamp: stacks-block-height,
        operator: tx-sender,
        efficiency-rating: efficiency-rating
      }
    )

    ;; Update reactor total
    (map-set reactors
      { reactor-id: reactor-id }
      (merge reactor { total-generated: (+ (get total-generated reactor) energy-amount) })
    )

    ;; Update global total
    (var-set total-energy-generated
      (+ (var-get total-energy-generated) energy-amount))

    ;; Mint energy credits (1 MWh = 100 credits)
    (try! (ft-mint? energy-credit (* energy-amount u100) tx-sender))

    (var-set next-event-id event-id)
    (ok event-id)
  )
)

;; Submit a research contribution
(define-public (submit-research-contribution
    (description (string-utf8 256))
    (credits-requested uint))
  (let
    (
      (contribution-id (+ (var-get next-contribution-id) u1))
    )
    (asserts! (> credits-requested u0) err-invalid-amount)

    (map-set research-contributions
      { contribution-id: contribution-id }
      {
        contributor: tx-sender,
        description: description,
        energy-credits-awarded: credits-requested,
        block-height: stacks-block-height,
        verified: false
      }
    )

    (var-set next-contribution-id contribution-id)
    (var-set total-research-contributions contribution-id)
    (ok contribution-id)
  )
)

;; Verify and award research contribution (owner only)
(define-public (verify-research-contribution (contribution-id uint))
  (let
    (
      (contribution (unwrap! (map-get? research-contributions
        { contribution-id: contribution-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get verified contribution) false) err-already-exists)

    ;; Mark as verified
    (map-set research-contributions
      { contribution-id: contribution-id }
      (merge contribution { verified: true })
    )

    ;; Award energy credits
    (try! (ft-mint? energy-credit
      (get energy-credits-awarded contribution)
      (get contributor contribution)))

    (ok true)
  )
)

;; Update reactor status
(define-public (update-reactor-status (reactor-id uint) (new-status uint))
  (let
    (
      (reactor (unwrap! (map-get? reactors { reactor-id: reactor-id }) err-not-found))
    )
    (asserts! (is-eq (get owner reactor) tx-sender) err-unauthorized)
    (asserts! (<= new-status status-decommissioned) err-invalid-amount)

    (map-set reactors
      { reactor-id: reactor-id }
      (merge reactor {
        status: new-status,
        last-maintenance: (if (is-eq new-status status-maintenance)
          stacks-block-height
          (get last-maintenance reactor))
      })
    )
    (ok true)
  )
)

;; Transfer energy credits
(define-public (transfer-credits (amount uint) (recipient principal))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-transfer? energy-credit amount tx-sender recipient))
    (ok true)
  )
)

;; read only functions
;;

;; Get reactor details
(define-read-only (get-reactor (reactor-id uint))
  (ok (map-get? reactors { reactor-id: reactor-id }))
)

;; Get power generation event
(define-read-only (get-generation-event (event-id uint))
  (ok (map-get? power-generation-events { event-id: event-id }))
)

;; Get research contribution
(define-read-only (get-research-contribution (contribution-id uint))
  (ok (map-get? research-contributions { contribution-id: contribution-id }))
)

;; Get energy credit balance
(define-read-only (get-energy-credit-balance (account principal))
  (ok (ft-get-balance energy-credit account))
)

;; Get total reactors
(define-read-only (get-total-reactors)
  (ok (var-get total-reactors))
)

;; Get total energy generated
(define-read-only (get-total-energy-generated)
  (ok (var-get total-energy-generated))
)

;; Get total research contributions
(define-read-only (get-total-research-contributions)
  (ok (var-get total-research-contributions))
)

;; Check if address owns a specific reactor
(define-read-only (is-reactor-owner (owner principal) (reactor-id uint))
  (ok (default-to false
    (get owned (map-get? reactor-ownership { owner: owner, reactor-id: reactor-id }))))
)

;; Get token name
(define-read-only (get-token-name)
  (ok "Energy Credit")
)

;; Get token symbol
(define-read-only (get-token-symbol)
  (ok "EGC")
)

;; Get total supply
(define-read-only (get-total-supply)
  (ok (ft-get-supply energy-credit))
)

;; private functions
;;

;; Helper function to validate reactor capacity
(define-private (is-valid-capacity (capacity uint))
  (and (>= capacity u1) (<= capacity u10000))  ;; 1 MW to 10,000 MW
)
