;; Pass Registry Contract  
;; Issues/refills passes with zone/time rules

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-invalid-params (err u104))
(define-constant err-pass-inactive (err u105))

;; Data Variables
(define-data-var next-pass-id uint u0)
(define-data-var total-passes uint u0)

;; Data Maps

;; Pass registry
(define-map passes
    { pass-id: uint }
    {
        owner: principal,
        pass-type: (string-ascii 20),
        balance: uint,
        zones: (list 10 uint),
        expiry: uint,
        active: bool,
        created-at: uint
    }
)

;; Zone rules
(define-map zone-rules
    { zone-id: uint }
    {
        base-fare: uint,
        peak-multiplier: uint,
        active: bool
    }
)

;; Time rules (peak hours)
(define-map time-rules
    { rule-id: uint }
    {
        start-hour: uint,
        end-hour: uint,
        is-peak: bool,
        active: bool
    }
)

;; Pass type configurations
(define-map pass-types
    { pass-type: (string-ascii 20) }
    {
        validity-period: uint,
        base-price: uint,
        unlimited: bool
    }
)

;; Public Functions

;; Register a new pass
(define-public (register-pass (pass-type (string-ascii 20)) (zones (list 10 uint)) (initial-balance uint))
    (let
        (
            (pass-id (var-get next-pass-id))
            (pass-config (unwrap! (map-get? pass-types { pass-type: pass-type }) err-invalid-params))
        )
        (asserts! (> initial-balance u0) err-invalid-params)
        
        (map-set passes
            { pass-id: pass-id }
            {
                owner: tx-sender,
                pass-type: pass-type,
                balance: initial-balance,
                zones: zones,
                expiry: (+ stacks-block-height (get validity-period pass-config)),
                active: true,
                created-at: stacks-block-height
            }
        )
        
        (var-set next-pass-id (+ pass-id u1))
        (var-set total-passes (+ (var-get total-passes) u1))
        (ok pass-id)
    )
)

;; Refill pass balance
(define-public (refill-pass (pass-id uint) (amount uint))
    (let
        (
            (pass (unwrap! (map-get? passes { pass-id: pass-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get owner pass)) err-unauthorized)
        (asserts! (get active pass) err-pass-inactive)
        (asserts! (> amount u0) err-invalid-params)
        
        (map-set passes
            { pass-id: pass-id }
            (merge pass { balance: (+ (get balance pass) amount) })
        )
        (ok true)
    )
)

;; Update pass zones
(define-public (update-pass-zones (pass-id uint) (new-zones (list 10 uint)))
    (let
        (
            (pass (unwrap! (map-get? passes { pass-id: pass-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get owner pass)) err-unauthorized)
        (asserts! (get active pass) err-pass-inactive)
        
        (map-set passes
            { pass-id: pass-id }
            (merge pass { zones: new-zones })
        )
        (ok true)
    )
)

;; Deactivate pass
(define-public (deactivate-pass (pass-id uint))
    (let
        (
            (pass (unwrap! (map-get? passes { pass-id: pass-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get owner pass)) err-unauthorized)
        
        (map-set passes
            { pass-id: pass-id }
            (merge pass { active: false })
        )
        (ok true)
    )
)

;; Deduct fare from pass
(define-public (deduct-fare (pass-id uint) (fare uint))
    (let
        (
            (pass (unwrap! (map-get? passes { pass-id: pass-id }) err-not-found))
        )
        (asserts! (get active pass) err-pass-inactive)
        (asserts! (>= (get balance pass) fare) err-insufficient-balance)
        
        (map-set passes
            { pass-id: pass-id }
            (merge pass { balance: (- (get balance pass) fare) })
        )
        (ok true)
    )
)

;; Set zone rules (owner only)
(define-public (set-zone-rules (zone-id uint) (base-fare uint) (peak-multiplier uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set zone-rules
            { zone-id: zone-id }
            {
                base-fare: base-fare,
                peak-multiplier: peak-multiplier,
                active: true
            }
        )
        (ok true)
    )
)

;; Set time rules (owner only)
(define-public (set-time-rules (rule-id uint) (start-hour uint) (end-hour uint) (is-peak bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (< start-hour u24) err-invalid-params)
        (asserts! (< end-hour u24) err-invalid-params)
        
        (map-set time-rules
            { rule-id: rule-id }
            {
                start-hour: start-hour,
                end-hour: end-hour,
                is-peak: is-peak,
                active: true
            }
        )
        (ok true)
    )
)

;; Configure pass type (owner only)
(define-public (configure-pass-type (pass-type (string-ascii 20)) (validity-period uint) (base-price uint) (unlimited bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set pass-types
            { pass-type: pass-type }
            {
                validity-period: validity-period,
                base-price: base-price,
                unlimited: unlimited
            }
        )
        (ok true)
    )
)

;; Read-only Functions

;; Get pass details
(define-read-only (get-pass (pass-id uint))
    (map-get? passes { pass-id: pass-id })
)

;; Get pass balance
(define-read-only (get-pass-balance (pass-id uint))
    (match (map-get? passes { pass-id: pass-id })
        pass (ok (get balance pass))
        err-not-found
    )
)

;; Check if pass is valid
(define-read-only (is-pass-valid (pass-id uint))
    (match (map-get? passes { pass-id: pass-id })
        pass (and
            (get active pass)
            (> (get expiry pass) stacks-block-height)
            (> (get balance pass) u0)
        )
        false
    )
)

;; Get zone rules
(define-read-only (get-zone-rules (zone-id uint))
    (map-get? zone-rules { zone-id: zone-id })
)

;; Get time rules
(define-read-only (get-time-rules (rule-id uint))
    (map-get? time-rules { rule-id: rule-id })
)

;; Calculate fare estimate
(define-read-only (calculate-fare (zone-id uint) (is-peak-hour bool))
    (match (map-get? zone-rules { zone-id: zone-id })
        rules
        (if is-peak-hour
            (ok (/ (* (get base-fare rules) (get peak-multiplier rules)) u100))
            (ok (get base-fare rules))
        )
        err-not-found
    )
)

;; Get total passes
(define-read-only (get-total-passes)
    (ok (var-get total-passes))
)

;; Get pass type config
(define-read-only (get-pass-type-config (pass-type (string-ascii 20)))
    (map-get? pass-types { pass-type: pass-type })
)

;; Initialize default pass types
(map-set pass-types { pass-type: "daily" } { validity-period: u144, base-price: u1000, unlimited: true })
(map-set pass-types { pass-type: "weekly" } { validity-period: u1008, base-price: u5000, unlimited: true })
(map-set pass-types { pass-type: "monthly" } { validity-period: u4320, base-price: u15000, unlimited: true })
(map-set pass-types { pass-type: "pay-per-ride" } { validity-period: u525600, base-price: u0, unlimited: false })

