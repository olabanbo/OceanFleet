;; OceanFleet - Maritime Trading Company Profit Distribution
;; A decentralized system for distributing trading voyage profits to ship investors

;; Constants
(define-constant FLEET_ADMIRAL tx-sender)
(define-constant ERR_ADMIRAL_ONLY (err u400))
(define-constant ERR_NOT_INVESTOR (err u401))
(define-constant ERR_INSUFFICIENT_VESSELS (err u402))
(define-constant ERR_PROFIT_WITHDRAWN (err u403))
(define-constant ERR_NO_PROFITS (err u404))
(define-constant ERR_INVALID_INVESTMENT (err u405))
(define-constant ERR_VOYAGE_NOT_FOUND (err u406))

;; Data Variables
(define-data-var total-fleet-vessels uint u1000000)
(define-data-var voyage-expedition-id uint u0)

;; Data Maps
(define-map investor-vessels principal uint)
(define-map voyage-expeditions uint {
    total-bounty: uint,
    bounty-per-vessel: uint,
    sailed-at: uint,
    is-profitable: bool
})
(define-map profit-withdrawals {expedition-id: uint, investor: principal} bool)

;; Private Functions
(define-private (calculate-investor-bounty (investor principal) (expedition-id uint))
    (let (
        (investor-fleet (default-to u0 (map-get? investor-vessels investor)))
        (expedition-data (unwrap! (map-get? voyage-expeditions expedition-id) (err ERR_VOYAGE_NOT_FOUND)))
    )
    (ok (* investor-fleet (get bounty-per-vessel expedition-data)))
    )
)

(define-private (is-fleet-admiral)
    (is-eq tx-sender FLEET_ADMIRAL)
)

;; Public Functions

;; Register investor's vessel ownership
(define-public (register-vessel-ownership (investor principal) (vessel-count uint))
    (begin
        (asserts! (is-fleet-admiral) ERR_ADMIRAL_ONLY)
        (asserts! (> vessel-count u0) ERR_INVALID_INVESTMENT)
        (ok (map-set investor-vessels investor vessel-count))
    )
)

;; Transfer vessel ownership between investors
(define-public (transfer-vessels (recipient principal) (vessel-count uint))
    (let (
        (sender-fleet (default-to u0 (map-get? investor-vessels tx-sender)))
    )
    (asserts! (>= sender-fleet vessel-count) ERR_INSUFFICIENT_VESSELS)
    (asserts! (> vessel-count u0) ERR_INVALID_INVESTMENT)
    
    (map-set investor-vessels tx-sender (- sender-fleet vessel-count))
    (map-set investor-vessels recipient (+ (default-to u0 (map-get? investor-vessels recipient)) vessel-count))
    (ok true)
    )
)

;; Launch a new profitable voyage expedition
(define-public (launch-voyage-expedition (total-bounty uint))
    (let (
        (new-expedition-id (+ (var-get voyage-expedition-id) u1))
        (bounty-per-fleet-vessel (/ total-bounty (var-get total-fleet-vessels)))
    )
    (asserts! (is-fleet-admiral) ERR_ADMIRAL_ONLY)
    (asserts! (> total-bounty u0) ERR_INVALID_INVESTMENT)
    
    (var-set voyage-expedition-id new-expedition-id)
    (map-set voyage-expeditions new-expedition-id {
        total-bounty: total-bounty,
        bounty-per-vessel: bounty-per-fleet-vessel,
        sailed-at: stacks-block-height,
        is-profitable: true
    })
    (ok new-expedition-id)
    )
)

;; Withdraw profits from a voyage expedition
(define-public (withdraw-profits (expedition-id uint))
    (let (
        (investor-fleet (default-to u0 (map-get? investor-vessels tx-sender)))
        (expedition-data (unwrap! (map-get? voyage-expeditions expedition-id) ERR_VOYAGE_NOT_FOUND))
        (already-withdrawn (default-to false (map-get? profit-withdrawals {expedition-id: expedition-id, investor: tx-sender})))
        (profit-share (unwrap! (calculate-investor-bounty tx-sender expedition-id) ERR_NO_PROFITS))
    )
    (asserts! (> investor-fleet u0) ERR_NOT_INVESTOR)
    (asserts! (not already-withdrawn) ERR_PROFIT_WITHDRAWN)
    (asserts! (get is-profitable expedition-data) ERR_VOYAGE_NOT_FOUND)
    (asserts! (> profit-share u0) ERR_NO_PROFITS)
    
    (map-set profit-withdrawals {expedition-id: expedition-id, investor: tx-sender} true)
    (ok profit-share)
    )
)

;; End a voyage expedition
(define-public (end-expedition (expedition-id uint))
    (let (
        (expedition-data (unwrap! (map-get? voyage-expeditions expedition-id) ERR_VOYAGE_NOT_FOUND))
    )
    (asserts! (is-fleet-admiral) ERR_ADMIRAL_ONLY)
    
    (map-set voyage-expeditions expedition-id (merge expedition-data {is-profitable: false}))
    (ok true)
    )
)

;; Read-only Functions

;; Get investor's vessel ownership
(define-read-only (get-vessel-ownership (investor principal))
    (default-to u0 (map-get? investor-vessels investor))
)

;; Get voyage expedition information
(define-read-only (get-voyage-expedition (expedition-id uint))
    (map-get? voyage-expeditions expedition-id)
)

;; Check if profits have been withdrawn
(define-read-only (has-withdrawn-profits (expedition-id uint) (investor principal))
    (default-to false (map-get? profit-withdrawals {expedition-id: expedition-id, investor: investor}))
)

;; Get total fleet vessels
(define-read-only (get-total-fleet-vessels)
    (var-get total-fleet-vessels)
)

;; Get current expedition ID
(define-read-only (get-current-expedition-id)
    (var-get voyage-expedition-id)
)

;; Calculate potential profit share for an investor
(define-read-only (get-potential-profit (investor principal) (expedition-id uint))
    (calculate-investor-bounty investor expedition-id)
)