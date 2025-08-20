;; HVAC Equipment Management Contract
;; Manages equipment registration, lifecycle, and specifications

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-EQUIPMENT-NOT-FOUND (err u101))
(define-constant ERR-EQUIPMENT-EXISTS (err u102))
(define-constant ERR-INVALID-INPUT (err u103))
(define-constant ERR-INVALID-STATUS (err u104))

;; Data Variables
(define-data-var next-equipment-id uint u1)

;; Data Maps
(define-map equipment-registry
  { equipment-id: uint }
  {
    equipment-type: (string-ascii 50),
    model: (string-ascii 100),
    serial-number: (string-ascii 50),
    installation-date: uint,
    warranty-expiry: uint,
    location: (string-ascii 100),
    status: (string-ascii 20),
    last-maintenance: uint,
    next-maintenance: uint,
    energy-rating: uint,
    owner: principal,
    created-at: uint
  }
)

(define-map equipment-owners
  { owner: principal }
  { equipment-count: uint }
)

(define-map equipment-maintenance-history
  { equipment-id: uint, maintenance-id: uint }
  {
    maintenance-date: uint,
    maintenance-type: (string-ascii 50),
    technician: principal,
    cost: uint,
    notes: (string-ascii 500)
  }
)

;; Private Functions
(define-private (is-valid-status (status (string-ascii 20)))
  (or
    (is-eq status "active")
    (is-eq status "maintenance")
    (is-eq status "inactive")
    (is-eq status "retired")
  )
)

(define-private (is-equipment-owner (equipment-id uint) (caller principal))
  (match (map-get? equipment-registry { equipment-id: equipment-id })
    equipment (is-eq (get owner equipment) caller)
    false
  )
)

;; Public Functions

;; Register new equipment
(define-public (register-equipment
  (equipment-type (string-ascii 50))
  (model (string-ascii 100))
  (serial-number (string-ascii 50))
  (installation-date uint)
  (warranty-expiry uint)
  (location (string-ascii 100))
  (energy-rating uint)
)
  (let
    (
      (equipment-id (var-get next-equipment-id))
      (caller tx-sender)
    )
    (asserts! (> (len equipment-type) u0) ERR-INVALID-INPUT)
    (asserts! (> (len model) u0) ERR-INVALID-INPUT)
    (asserts! (> (len serial-number) u0) ERR-INVALID-INPUT)
    (asserts! (> warranty-expiry installation-date) ERR-INVALID-INPUT)
    (asserts! (<= energy-rating u100) ERR-INVALID-INPUT)

    ;; Register equipment
    (map-set equipment-registry
      { equipment-id: equipment-id }
      {
        equipment-type: equipment-type,
        model: model,
        serial-number: serial-number,
        installation-date: installation-date,
        warranty-expiry: warranty-expiry,
        location: location,
        status: "active",
        last-maintenance: u0,
        next-maintenance: (+ installation-date u7776000), ;; 90 days
        energy-rating: energy-rating,
        owner: caller,
        created-at: block-height
      }
    )

    ;; Update owner equipment count
    (map-set equipment-owners
      { owner: caller }
      { equipment-count: (+ (get-equipment-count caller) u1) }
    )

    ;; Increment next equipment ID
    (var-set next-equipment-id (+ equipment-id u1))

    (ok equipment-id)
  )
)

;; Update equipment status
(define-public (update-equipment-status (equipment-id uint) (new-status (string-ascii 20)))
  (let
    (
      (caller tx-sender)
      (equipment (unwrap! (map-get? equipment-registry { equipment-id: equipment-id }) ERR-EQUIPMENT-NOT-FOUND))
    )
    (asserts! (is-equipment-owner equipment-id caller) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-status new-status) ERR-INVALID-STATUS)

    (map-set equipment-registry
      { equipment-id: equipment-id }
      (merge equipment { status: new-status })
    )

    (ok true)
  )
)

;; Update maintenance dates
(define-public (update-maintenance-dates (equipment-id uint) (last-maintenance uint) (next-maintenance uint))
  (let
    (
      (caller tx-sender)
      (equipment (unwrap! (map-get? equipment-registry { equipment-id: equipment-id }) ERR-EQUIPMENT-NOT-FOUND))
    )
    (asserts! (is-equipment-owner equipment-id caller) ERR-NOT-AUTHORIZED)
    (asserts! (> next-maintenance last-maintenance) ERR-INVALID-INPUT)

    (map-set equipment-registry
      { equipment-id: equipment-id }
      (merge equipment {
        last-maintenance: last-maintenance,
        next-maintenance: next-maintenance
      })
    )

    (ok true)
  )
)

;; Record maintenance history
(define-public (record-maintenance
  (equipment-id uint)
  (maintenance-id uint)
  (maintenance-type (string-ascii 50))
  (technician principal)
  (cost uint)
  (notes (string-ascii 500))
)
  (let
    (
      (caller tx-sender)
    )
    (asserts! (is-equipment-owner equipment-id caller) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? equipment-registry { equipment-id: equipment-id })) ERR-EQUIPMENT-NOT-FOUND)

    (map-set equipment-maintenance-history
      { equipment-id: equipment-id, maintenance-id: maintenance-id }
      {
        maintenance-date: block-height,
        maintenance-type: maintenance-type,
        technician: technician,
        cost: cost,
        notes: notes
      }
    )

    (ok true)
  )
)

;; Transfer equipment ownership
(define-public (transfer-equipment (equipment-id uint) (new-owner principal))
  (let
    (
      (caller tx-sender)
      (equipment (unwrap! (map-get? equipment-registry { equipment-id: equipment-id }) ERR-EQUIPMENT-NOT-FOUND))
      (current-owner (get owner equipment))
    )
    (asserts! (is-eq caller current-owner) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq current-owner new-owner)) ERR-INVALID-INPUT)

    ;; Update equipment owner
    (map-set equipment-registry
      { equipment-id: equipment-id }
      (merge equipment { owner: new-owner })
    )

    ;; Update old owner count
    (map-set equipment-owners
      { owner: current-owner }
      { equipment-count: (- (get-equipment-count current-owner) u1) }
    )

    ;; Update new owner count
    (map-set equipment-owners
      { owner: new-owner }
      { equipment-count: (+ (get-equipment-count new-owner) u1) }
    )

    (ok true)
  )
)

;; Read-only Functions

;; Get equipment details
(define-read-only (get-equipment (equipment-id uint))
  (map-get? equipment-registry { equipment-id: equipment-id })
)

;; Get equipment count for owner
(define-read-only (get-equipment-count (owner principal))
  (default-to u0 (get equipment-count (map-get? equipment-owners { owner: owner })))
)

;; Get maintenance history
(define-read-only (get-maintenance-history (equipment-id uint) (maintenance-id uint))
  (map-get? equipment-maintenance-history { equipment-id: equipment-id, maintenance-id: maintenance-id })
)

;; Check if equipment needs maintenance
(define-read-only (needs-maintenance (equipment-id uint))
  (match (map-get? equipment-registry { equipment-id: equipment-id })
    equipment (< (get next-maintenance equipment) block-height)
    false
  )
)

;; Get equipment by status
(define-read-only (get-equipment-status (equipment-id uint))
  (match (map-get? equipment-registry { equipment-id: equipment-id })
    equipment (some (get status equipment))
    none
  )
)

;; Check warranty status
(define-read-only (is-under-warranty (equipment-id uint))
  (match (map-get? equipment-registry { equipment-id: equipment-id })
    equipment (> (get warranty-expiry equipment) block-height)
    false
  )
)
