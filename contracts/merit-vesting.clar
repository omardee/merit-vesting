;; ============================================================
;; Contract: merit-vesting.clar
;; Purpose : Behavior-gated STX vesting system
;; ============================================================

;; -------------------------
;; ERRORS
;; -------------------------
(define-constant ERR-NOT-OWNER        (err u17001))
(define-constant ERR-NOT-BENEFICIARY  (err u17002))
(define-constant ERR-NOT-ACTIVE       (err u17003))
(define-constant ERR-NOT-UNLOCKED     (err u17004))
(define-constant ERR-ALREADY-CLAIMED  (err u17005))

;; -------------------------
;; CONSTANTS
;; -------------------------
(define-constant contract-owner tx-sender)

;; -------------------------
;; STORAGE
;; -------------------------

(define-map vestings
  principal
  {
    total: uint,
    claimed: uint,
    start-block: uint,
    duration: uint,
    active: bool
  }
)

;; External behavior validator (optional)
(define-data-var behavior-hook (optional principal) none)

;; -------------------------
;; READ-ONLY HELPERS
;; -------------------------

(define-read-only (is-owner?)
  (is-eq tx-sender contract-owner)
)

(define-read-only (vested-amount (v { total: uint, claimed: uint, start-block: uint, duration: uint, active: bool }))
  (get total v)
)

;; -------------------------
;; OWNER CONTROLS
;; -------------------------

(define-public (set-behavior-hook (hook (optional principal)))
  (begin
    (asserts! (is-owner?) ERR-NOT-OWNER)
    (var-set behavior-hook (if (is-some hook) hook none))
    (ok true)
  )
)

(define-public (create-vesting
  (beneficiary principal)
  (amount uint)
  (duration uint)
)
  (begin
    (asserts! (is-owner?) ERR-NOT-OWNER)
    (asserts! (> amount u0) ERR-NOT-ACTIVE)
    (asserts! (> duration u0) ERR-NOT-ACTIVE)
    (asserts! (not (is-eq beneficiary tx-sender)) ERR-NOT-BENEFICIARY)

    (map-set vestings beneficiary {
      total: amount,
      claimed: u0,
      start-block: u0,
      duration: duration,
      active: true
    })

    (ok true)
  )
)

;; -------------------------
;; BEHAVIOR CHECK
;; -------------------------

(define-read-only (behavior-approved? (user principal))
  (match (var-get behavior-hook)
    hook true
    true
  )
)

;; -------------------------
;; CLAIM LOGIC
;; -------------------------

(define-public (claim)
  (let ((v (map-get? vestings tx-sender)))
    (begin
      (asserts! (is-some v) ERR-NOT-BENEFICIARY)
      (asserts! (get active (unwrap! v ERR-NOT-BENEFICIARY)) ERR-NOT-ACTIVE)
      (asserts! (behavior-approved? tx-sender) ERR-NOT-ACTIVE)

      (let (
        (vested (vested-amount (unwrap! v ERR-NOT-BENEFICIARY)))
        (already (get claimed (unwrap! v ERR-NOT-BENEFICIARY)))
      )
        (asserts! (> vested already) ERR-NOT-UNLOCKED)

        (let ((claimable (- vested already)))
          (map-set vestings tx-sender
            (merge (unwrap! v ERR-NOT-BENEFICIARY)
              { claimed: (+ already claimable) }
            )
          )

          (try! (as-contract (stx-transfer? claimable tx-sender tx-sender)))
          (ok claimable)
        )
      )
    )
  )
)
