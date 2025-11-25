;; title: CarbonRetire
;; version: 1.0.0
;; summary: A smart contract for permanently retiring carbon credits with transparent proof of environmental impact
;; description: This contract allows users to retire carbon credits on-chain, providing immutable proof of environmental impact.
;;              Each retirement is recorded with metadata including amount, timestamp, and optional project information.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-already-retired (err u104))
(define-constant err-invalid-credit (err u105))

;; data vars
;;
(define-data-var retirement-nonce uint u0)
(define-data-var total-carbon-retired uint u0)
(define-data-var contract-paused bool false)

;; data maps
;;
;; Map to store carbon credit information
(define-map carbon-credits
    { credit-id: uint }
    {
        issuer: principal,
        amount: uint,
        project-name: (string-ascii 100),
        vintage-year: uint,
        certified: bool,
        retired: bool
    }
)

;; Map to store retirement records
(define-map retirements
    { retirement-id: uint }
    {
        credit-id: uint,
        retiree: principal,
        amount: uint,
        timestamp: uint,
        reason: (string-ascii 200),
        block-height: uint
    }
)

;; Map to track total retirements by user
(define-map user-retirement-totals
    { user: principal }
    { total-retired: uint }
)

;; Map to track retirement IDs per user for enumeration
(define-map user-retirements
    { user: principal, index: uint }
    { retirement-id: uint }
)

;; Map to track how many retirements each user has
(define-map user-retirement-counts
    { user: principal }
    { count: uint }
)

;; public functions
;;

;; Issue a new carbon credit (only issuer can do this)
(define-public (issue-carbon-credit (credit-id uint) (amount uint) (project-name (string-ascii 100)) (vintage-year uint))
    (let
        (
            (existing-credit (map-get? carbon-credits { credit-id: credit-id }))
        )
        (asserts! (is-none existing-credit) err-already-retired)
        (asserts! (> amount u0) err-invalid-amount)
        (ok (map-set carbon-credits
            { credit-id: credit-id }
            {
                issuer: tx-sender,
                amount: amount,
                project-name: project-name,
                vintage-year: vintage-year,
                certified: false,
                retired: false
            }
        ))
    )
)

;; Certify a carbon credit (only contract owner can certify)
(define-public (certify-credit (credit-id uint))
    (let
        (
            (credit (unwrap! (map-get? carbon-credits { credit-id: credit-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set carbon-credits
            { credit-id: credit-id }
            (merge credit { certified: true })
        ))
    )
)

;; Retire carbon credits - the core function
(define-public (retire-carbon-credit (credit-id uint) (amount uint) (reason (string-ascii 200)))
    (let
        (
            (credit (unwrap! (map-get? carbon-credits { credit-id: credit-id }) err-not-found))
            (retirement-id (var-get retirement-nonce))
            (current-user-total (default-to u0 (get total-retired (map-get? user-retirement-totals { user: tx-sender }))))
            (current-user-count (default-to u0 (get count (map-get? user-retirement-counts { user: tx-sender }))))
        )
        ;; Validations
        (asserts! (not (var-get contract-paused)) err-unauthorized)
        (asserts! (not (get retired credit)) err-already-retired)
        (asserts! (>= (get amount credit) amount) err-invalid-amount)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (get certified credit) err-invalid-credit)

        ;; Mark credit as retired
        (map-set carbon-credits
            { credit-id: credit-id }
            (merge credit { retired: true })
        )

        ;; Record the retirement
        (map-set retirements
            { retirement-id: retirement-id }
            {
                credit-id: credit-id,
                retiree: tx-sender,
                amount: amount,
                timestamp: stacks-block-height,
                reason: reason,
                block-height: stacks-block-height
            }
        )

        ;; Update user's total retirements
        (map-set user-retirement-totals
            { user: tx-sender }
            { total-retired: (+ current-user-total amount) }
        )

        ;; Add retirement ID to user's list
        (map-set user-retirements
            { user: tx-sender, index: current-user-count }
            { retirement-id: retirement-id }
        )

        ;; Update user's retirement count
        (map-set user-retirement-counts
            { user: tx-sender }
            { count: (+ current-user-count u1) }
        )

        ;; Update global total
        (var-set total-carbon-retired (+ (var-get total-carbon-retired) amount))

        ;; Increment retirement nonce
        (var-set retirement-nonce (+ retirement-id u1))

        (ok retirement-id)
    )
)

;; Pause/unpause contract (only owner)
(define-public (set-contract-paused (paused bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (var-set contract-paused paused))
    )
)

;; read only functions
;;

;; Get carbon credit details
(define-read-only (get-carbon-credit (credit-id uint))
    (map-get? carbon-credits { credit-id: credit-id })
)

;; Get retirement details
(define-read-only (get-retirement (retirement-id uint))
    (map-get? retirements { retirement-id: retirement-id })
)

;; Get total carbon retired globally
(define-read-only (get-total-carbon-retired)
    (ok (var-get total-carbon-retired))
)

;; Get user's total retired carbon
(define-read-only (get-user-retirement-total (user principal))
    (ok (default-to u0 (get total-retired (map-get? user-retirement-totals { user: user }))))
)

;; Get user's retirement count
(define-read-only (get-user-retirement-count (user principal))
    (ok (default-to u0 (get count (map-get? user-retirement-counts { user: user }))))
)

;; Get specific retirement ID for a user by index
(define-read-only (get-user-retirement-at-index (user principal) (index uint))
    (map-get? user-retirements { user: user, index: index })
)

;; Get current retirement nonce (next retirement ID)
(define-read-only (get-retirement-nonce)
    (ok (var-get retirement-nonce))
)

;; Check if contract is paused
(define-read-only (is-contract-paused)
    (ok (var-get contract-paused))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; Verify a retirement (useful for third-party verification)
(define-read-only (verify-retirement (retirement-id uint))
    (let
        (
            (retirement (map-get? retirements { retirement-id: retirement-id }))
        )
        (ok {
            exists: (is-some retirement),
            retirement: retirement
        })
    )
)

;; private functions
;;
