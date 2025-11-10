;; Fare Router Contract
;; Splits fares among operators based on validated taps

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-unauthorized (err u202))
(define-constant err-invalid-tap (err u203))
(define-constant err-already-processed (err u204))

;; Data Variables
(define-data-var next-tap-id uint u0)
(define-data-var next-journey-id uint u0)
(define-data-var settlement-period uint u0)

;; Data Maps

;; Operator registry
(define-map operators
    { operator-id: uint }
    {
        name: (string-utf8 50),
        operator-type: (string-ascii 10),
        revenue-share: uint,
        total-revenue: uint,
        pending-settlement: uint,
        active: bool
    }
)

;; Tap records
(define-map taps
    { tap-id: uint }
    {
        pass-id: uint,
        operator-id: uint,
        tap-type: (string-ascii 3),
        zone-id: uint,
        timestamp: uint,
        processed: bool
    }
)

;; Journey records
(define-map journeys
    { journey-id: uint }
    {
        pass-id: uint,
        tap-in-id: uint,
        tap-out-id: uint,
        operator-id: uint,
        fare: uint,
        validated: bool,
        settled: bool
    }
)

;; Settlement tracking
(define-map settlements
    { period: uint, operator-id: uint }
    { amount: uint, processed: bool }
)

;; Public Functions

;; Register operator
(define-public (register-operator (operator-id uint) (name (string-utf8 50)) (operator-type (string-ascii 10)) (revenue-share uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set operators
            { operator-id: operator-id }
            {
                name: name,
                operator-type: operator-type,
                revenue-share: revenue-share,
                total-revenue: u0,
                pending-settlement: u0,
                active: true
            }
        )
        (ok true)
    )
)

;; Record tap
(define-public (record-tap (pass-id uint) (operator-id uint) (tap-type (string-ascii 3)) (zone-id uint))
    (let
        (
            (tap-id (var-get next-tap-id))
        )
        (map-set taps
            { tap-id: tap-id }
            {
                pass-id: pass-id,
                operator-id: operator-id,
                tap-type: tap-type,
                zone-id: zone-id,
                timestamp: stacks-block-height,
                processed: false
            }
        )
        
        (var-set next-tap-id (+ tap-id u1))
        (ok tap-id)
    )
)

;; Validate journey
(define-public (validate-journey (tap-in-id uint) (tap-out-id uint) (fare uint))
    (let
        (
            (journey-id (var-get next-journey-id))
            (tap-in (unwrap! (map-get? taps { tap-id: tap-in-id }) err-not-found))
            (tap-out (unwrap! (map-get? taps { tap-id: tap-out-id }) err-not-found))
            (operator (unwrap! (map-get? operators { operator-id: (get operator-id tap-in) }) err-not-found))
        )
        (asserts! (is-eq (get pass-id tap-in) (get pass-id tap-out)) err-invalid-tap)
        (asserts! (not (get processed tap-in)) err-already-processed)
        
        (map-set journeys
            { journey-id: journey-id }
            {
                pass-id: (get pass-id tap-in),
                tap-in-id: tap-in-id,
                tap-out-id: tap-out-id,
                operator-id: (get operator-id tap-in),
                fare: fare,
                validated: true,
                settled: false
            }
        )
        
        ;; Mark taps as processed
        (map-set taps { tap-id: tap-in-id } (merge tap-in { processed: true }))
        (map-set taps { tap-id: tap-out-id } (merge tap-out { processed: true }))
        
        ;; Update operator pending settlement
        (map-set operators
            { operator-id: (get operator-id tap-in) }
            (merge operator { pending-settlement: (+ (get pending-settlement operator) fare) })
        )
        
        (var-set next-journey-id (+ journey-id u1))
        (ok journey-id)
    )
)

;; Process settlement
(define-public (process-settlement (operator-id uint))
    (let
        (
            (operator (unwrap! (map-get? operators { operator-id: operator-id }) err-not-found))
            (period (var-get settlement-period))
            (amount (get pending-settlement operator))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set settlements
            { period: period, operator-id: operator-id }
            { amount: amount, processed: true }
        )
        
        (map-set operators
            { operator-id: operator-id }
            (merge operator {
                total-revenue: (+ (get total-revenue operator) amount),
                pending-settlement: u0
            })
        )
        
        (ok amount)
    )
)

;; Advance settlement period
(define-public (advance-settlement-period)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set settlement-period (+ (var-get settlement-period) u1))
        (ok (var-get settlement-period))
    )
)

;; Update operator share
(define-public (update-operator-share (operator-id uint) (new-share uint))
    (let
        (
            (operator (unwrap! (map-get? operators { operator-id: operator-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set operators
            { operator-id: operator-id }
            (merge operator { revenue-share: new-share })
        )
        (ok true)
    )
)

;; Read-only Functions

;; Get operator
(define-read-only (get-operator (operator-id uint))
    (map-get? operators { operator-id: operator-id })
)

;; Get tap record
(define-read-only (get-tap-record (tap-id uint))
    (map-get? taps { tap-id: tap-id })
)

;; Get journey
(define-read-only (get-journey (journey-id uint))
    (map-get? journeys { journey-id: journey-id })
)

;; Calculate operator share
(define-read-only (calculate-operator-share (operator-id uint) (total-fare uint))
    (match (map-get? operators { operator-id: operator-id })
        operator (ok (/ (* total-fare (get revenue-share operator)) u100))
        err-not-found
    )
)

;; Get pending settlement
(define-read-only (get-pending-settlement (operator-id uint))
    (match (map-get? operators { operator-id: operator-id })
        operator (ok (get pending-settlement operator))
        err-not-found
    )
)

;; Get operator revenue
(define-read-only (get-operator-revenue (operator-id uint))
    (match (map-get? operators { operator-id: operator-id })
        operator (ok (get total-revenue operator))
        err-not-found
    )
)

;; Get settlement info
(define-read-only (get-settlement (period uint) (operator-id uint))
    (map-get? settlements { period: period, operator-id: operator-id })
)

;; Get current settlement period
(define-read-only (get-settlement-period)
    (ok (var-get settlement-period))
)

