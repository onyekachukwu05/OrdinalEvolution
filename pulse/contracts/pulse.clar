;; OrdinalEvolution - Dynamic NFTs that evolve based on Bitcoin block data
;; A revolutionary NFT collection where each token evolves based on Bitcoin blockchain metrics

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-not-found (err u102))
(define-constant err-already-minted (err u103))
(define-constant err-mint-limit-reached (err u104))
(define-constant err-invalid-evolution (err u105))
(define-constant err-transfer-failed (err u106))
(define-constant err-nft-mint-failed (err u107))

;; NFT Definition
(define-non-fungible-token ordinal-evolution uint)

;; Data Variables
(define-data-var last-token-id uint u0)
(define-data-var max-supply uint u10000)
(define-data-var mint-price uint u1000000) ;; 1 STX in microSTX
(define-data-var base-uri (string-ascii 256) "ipfs://")

;; Evolution Stages
(define-constant stage-egg u0)
(define-constant stage-hatchling u1)
(define-constant stage-juvenile u2)
(define-constant stage-adult u3)
(define-constant stage-ancient u4)

;; Data Maps
(define-map token-evolution-data
    uint
    {
        stage: uint,
        birth-block: uint,
        last-evolution-block: uint,
        evolution-count: uint,
        bitcoin-hash-influence: uint,
        rarity-score: uint
    }
)

(define-map token-metadata
    uint
    {
        name: (string-ascii 64),
        uri: (string-ascii 256)
    }
)

;; Read-only functions

(define-read-only (get-last-token-id)
    (ok (var-get last-token-id))
)

(define-read-only (get-token-uri (token-id uint))
    (ok (get uri (map-get? token-metadata token-id)))
)

(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? ordinal-evolution token-id))
)

(define-read-only (get-evolution-data (token-id uint))
    (ok (map-get? token-evolution-data token-id))
)

(define-read-only (get-current-stage (token-id uint))
    (match (map-get? token-evolution-data token-id)
        evolution-data (ok (get stage evolution-data))
        err-token-not-found
    )
)

(define-read-only (calculate-evolution-eligibility (token-id uint))
    (let
        (
            (evolution-data (unwrap! (map-get? token-evolution-data token-id) err-token-not-found))
            (current-block block-height)
            (last-evolution (get last-evolution-block evolution-data))
            (current-stage (get stage evolution-data))
            (blocks-since-evolution (- current-block last-evolution))
        )
        (ok {
            eligible: (and 
                (< current-stage stage-ancient)
                (>= blocks-since-evolution u144) ;; ~1 day in Bitcoin blocks
            ),
            blocks-until-eligible: (if (>= blocks-since-evolution u144) 
                u0 
                (- u144 blocks-since-evolution)
            ),
            current-stage: current-stage,
            next-stage: (+ current-stage u1)
        })
    )
)

;; Private functions

(define-private (calculate-rarity-score (block-hash (buff 32)))
    ;; Simple rarity calculation based on block hash
    ;; In production, use more sophisticated algorithm
    (let
        (
            (hash-sum (fold + (list 
                (convert-buff-to-uint (unwrap-panic (as-max-len? (unwrap-panic (slice? block-hash u0 u1)) u1)))
                (convert-buff-to-uint (unwrap-panic (as-max-len? (unwrap-panic (slice? block-hash u1 u2)) u1)))
                (convert-buff-to-uint (unwrap-panic (as-max-len? (unwrap-panic (slice? block-hash u2 u3)) u1)))
            ) u0))
        )
        (mod hash-sum u100)
    )
)

(define-private (convert-buff-to-uint (byte (buff 1)))
    (buff-to-uint-le byte)
)

;; Public functions

(define-public (mint (name (string-ascii 64)))
    (let
        (
            (token-id (+ (var-get last-token-id) u1))
            (current-block block-height)
        )
        ;; Check supply limit
        (asserts! (< (var-get last-token-id) (var-get max-supply)) err-mint-limit-reached)
        
        ;; Transfer payment
        (unwrap! (stx-transfer? (var-get mint-price) tx-sender contract-owner) err-transfer-failed)
        
        ;; Mint NFT
        (unwrap! (nft-mint? ordinal-evolution token-id tx-sender) err-nft-mint-failed)
        
        ;; Initialize evolution data
        (map-set token-evolution-data token-id {
            stage: stage-egg,
            birth-block: current-block,
            last-evolution-block: current-block,
            evolution-count: u0,
            bitcoin-hash-influence: u0,
            rarity-score: u50
        })
        
        ;; Set metadata
        (map-set token-metadata token-id {
            name: name,
            uri: (var-get base-uri)
        })
        
        ;; Update counter
        (var-set last-token-id token-id)
        
        (ok token-id)
    )
)

(define-public (evolve (token-id uint))
    (let
        (
            (token-owner (unwrap! (nft-get-owner? ordinal-evolution token-id) err-token-not-found))
            (evolution-data (unwrap! (map-get? token-evolution-data token-id) err-token-not-found))
            (current-block block-height)
            (blocks-since-evolution (- current-block (get last-evolution-block evolution-data)))
            (current-stage (get stage evolution-data))
        )
        ;; Verify caller is token owner
        (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
        
        ;; Check evolution eligibility
        (asserts! (>= blocks-since-evolution u144) err-invalid-evolution)
        (asserts! (< current-stage stage-ancient) err-invalid-evolution)
        
        ;; Update evolution data
        (map-set token-evolution-data token-id {
            stage: (+ current-stage u1),
            birth-block: (get birth-block evolution-data),
            last-evolution-block: current-block,
            evolution-count: (+ (get evolution-count evolution-data) u1),
            bitcoin-hash-influence: (get bitcoin-hash-influence evolution-data),
            rarity-score: (get rarity-score evolution-data)
        })
        
        (ok true)
    )
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (nft-transfer? ordinal-evolution token-id sender recipient)
    )
)

;; Admin functions

(define-public (set-base-uri (new-uri (string-ascii 256)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set base-uri new-uri)
        (ok true)
    )
)

(define-public (set-mint-price (new-price uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set mint-price new-price)
        (ok true)
    )
)

(define-public (set-max-supply (new-max uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set max-supply new-max)
        (ok true)
    )
)